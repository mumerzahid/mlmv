const functions = require('firebase-functions');
const fetch = require('node-fetch');
const twilio = require('twilio');
const sgMail = require('@sendgrid/mail');
const { createClient } = require('@supabase/supabase-js');
require('dotenv').config();

// Helper to get config from either firebase config or process.env
const getConfig = (path) => {
  const parts = path.split('.');
  let val = functions.config();
  for (const part of parts) {
    val = val ? val[part] : undefined;
  }
  return val || process.env[parts.join('_').toUpperCase()];
};

const getAppWebOrigin = () => {
  const origin =
    getConfig('app.web_origin') ||
    process.env.APP_WEB_ORIGIN ||
    'https://app.mylifemyvoice.org.nz';
  const trimmed = origin.replace(/\/+$/, '').trim();
  if (trimmed.startsWith('https://')) return trimmed;
  if (trimmed.startsWith('http://')) {
    return `https://${trimmed.slice('http://'.length)}`;
  }
  return `https://${trimmed}`;
};

const ensureHttpsUrl = (url) => {
  const trimmed = String(url || '').trim();
  if (!trimmed) return trimmed;
  if (trimmed.startsWith('https://')) return trimmed;
  if (trimmed.startsWith('http://')) {
    return `https://${trimmed.slice('http://'.length)}`;
  }
  return `https://${trimmed}`;
};

const liveChatInviteJoinUrl = (sessionId, contactName) => {
  const base = `${getAppWebOrigin()}/emergency/guest`;
  const token = encodeGuestInviteToken(sessionId, contactName);
  return ensureHttpsUrl(`${base}?invite=${encodeURIComponent(token)}`);
};

/** Opaque invite token — must match Flutter emergency_guest_invite_token.dart */
const GUEST_INVITE_KEY = 'mlmv-guest-invite-v1';

function xorBytes(bytes) {
  const key = Buffer.from(GUEST_INVITE_KEY, 'utf8');
  const out = Buffer.alloc(bytes.length);
  for (let i = 0; i < bytes.length; i += 1) {
    out[i] = bytes[i] ^ key[i % key.length];
  }
  return out;
}

function encodeGuestInviteToken(sessionId, contactName) {
  const payload = { s: String(sessionId).trim() };
  const name = contactName && String(contactName).trim();
  if (name) payload.n = name;
  const jsonBytes = Buffer.from(JSON.stringify(payload), 'utf8');
  return xorBytes(jsonBytes).toString('hex');
}

function dedupeEmergencyContacts(contacts) {
  const seen = new Set();
  const result = [];
  for (const contact of contacts) {
    if (!contact || typeof contact !== 'object') continue;
    const email = String(contact.email || '').replace(/\s+/g, '').toLowerCase();
    const phone = String(contact.phone || '').replace(/\D/g, '');
    const name = String(contact.name || '').trim();
    const key = email || `${name}|${phone}`;
    if (!key || seen.has(key)) continue;
    seen.add(key);
    result.push(contact);
  }
  return result;
}

function formatPhoneForTwilio(phone) {
  const trimmed = String(phone || '').trim();
  if (!trimmed) return trimmed;
  if (trimmed.startsWith('+')) return trimmed;

  const digits = trimmed.replace(/\D/g, '');
  if (digits.startsWith('64')) return `+${digits}`;
  if (digits.startsWith('0') && digits.length >= 9) {
    return `+64${digits.slice(1)}`;
  }
  return trimmed;
}

// Initialize SendGrid
const sgKey = getConfig('sendgrid.key');
if (sgKey) {
  sgMail.setApiKey(sgKey);
}

/**
 * Stream Chat Webhook Handler
 * Receives channel and message events from Stream Chat and logs them to Hasura
 * Handles: channel.created, message.new, message.updated, message.deleted
 */
exports.streamWebhook = functions.https.onRequest(async (req, res) => {
  // Only accept POST requests
  if (req.method !== 'POST') {
    return res.status(405).send('Method Not Allowed');
  }

  try {
    const event = req.body;
    
    // Validate event has required fields
    if (!event.type || !event.channel_id) {
      console.error('Invalid webhook payload:', event);
      return res.status(400).send('Invalid payload');
    }

    const eventType = event.type; // e.g., 'channel.created', 'message.new'
    const channelId = event.channel_id;
    
    let messageId = null;
    let userId = null;

    // Extract data based on event type
    if (eventType === 'channel.created') {
      // For channel creation, get the user who created it
      userId = event.channel?.created_by?.id || event.user?.id;
      console.log(`Processing ${eventType} event for channel ${channelId} by user ${userId}`);
    } else if (event.message) {
      // For message events
      messageId = event.message.id;
      userId = event.message.user.id;
      console.log(`Processing ${eventType} event for message ${messageId} in channel ${channelId}`);
    } else {
      console.error('Event missing required message or channel data:', event);
      return res.status(400).send('Invalid event structure');
    }

    if (!userId) {
      console.error('Could not determine user_id from event:', event);
      return res.status(400).send('Missing user_id');
    }

    // Get Hasura credentials from environment
    const hasuraUrl = functions.config().hasura.url;
    const hasuraAdminSecret = functions.config().hasura.admin_secret;

    if (!hasuraUrl || !hasuraAdminSecret) {
      console.error('Missing HASURA_URL or HASURA_ADMIN_SECRET environment variables');
      return res.status(500).send('Server configuration error');
    }

    // Insert event into Hasura
    const mutation = `
      mutation InsertChatMessageEvent($event_type: String!, $channel_id: String!, $message_id: String, $user_id: uuid!, $raw_event: jsonb!) {
        insert_chat_message_events_one(object: {
          event_type: $event_type
          channel_id: $channel_id
          message_id: $message_id
          user_id: $user_id
          raw_event: $raw_event
        }) {
          id
        }
      }
    `;

    const variables = {
      event_type: eventType,
      channel_id: channelId,
      message_id: messageId,
      user_id: userId,
      raw_event: event
    };

    const response = await fetch(hasuraUrl, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'x-hasura-admin-secret': hasuraAdminSecret
      },
      body: JSON.stringify({
        query: mutation,
        variables: variables
      })
    });

    const result = await response.json();

    if (result.errors) {
      console.error('Hasura mutation error:', result.errors);
      return res.status(500).send('Database error');
    }

    console.log('Successfully logged event:', result.data);
    return res.status(200).send('OK');

  } catch (error) {
    console.error('Error processing webhook:', error);
    return res.status(500).send('Internal server error');
  }
});

/**
 * Supabase Webhook Handler for Emergency Notifications
 * Triggered when a new log is inserted into 'emergency_logs'
 */
exports.sendEmergencyNotification = functions.https.onRequest(async (req, res) => {
  if (req.method !== 'POST') {
    return res.status(405).send('Method Not Allowed');
  }

  try {
    const payload = req.body;
    if (payload.type !== 'INSERT' || payload.table !== 'emergency_logs') {
      return res.status(200).send('Ignoring non-insert event');
    }

    const record = payload.record;
    const { emergency_id, user_id, log_type, message, media_path } = record;

    // 0. Skip notifications for periodic location pings (the link handles this)
    if (log_type === 'LOCATION') {
      return res.status(200).send('Periodic location update - skipped notification');
    }

    // Initialize Supabase Admin Client
    const supabaseUrl = getConfig('supabase.url');
    const supabaseKey = getConfig('supabase.key');
    if (!supabaseUrl || !supabaseKey) {
      console.error('Missing Supabase configuration');
      return res.status(500).send('Configuration error');
    }
    const supabase = createClient(supabaseUrl, supabaseKey);

    // 1. Fetch User's Emergency Plan (for contacts)
    const { data: plan, error: planError } = await supabase
      .from('emergency_plans')
      .select('contacts, full_name')
      .eq('user_id', user_id)
      .maybeSingle();

    if (planError || !plan) {
      console.error('Error fetching plan or plan not found:', planError);
      return res.status(404).send('Plan not found');
    }

    const planContacts = dedupeEmergencyContacts(plan.contacts || []);

    // 2. Fetch Session info (for context)
    const { data: session } = await supabase
      .from('emergency_sessions')
      .select('incident_type, send_sms, send_email, temporary_contacts')
      .eq('id', emergency_id)
      .maybeSingle();

    const allContacts = dedupeEmergencyContacts([
      ...planContacts,
      ...(Array.isArray(session?.temporary_contacts) ? session.temporary_contacts : []),
    ]);
    if (allContacts.length === 0) {
      return res.status(200).send('No contacts to notify');
    }

    const incidentType = session ? session.incident_type : 'Unknown Emergency';
    const sendSms = session?.send_sms !== false;
    const sendEmail = session?.send_email !== false;
    const senderName = plan.full_name || 'A user';

    const trackingUrl = `https://peer-support-mlmv.web.app/track.html?id=${emergency_id}`;

    // Include shared live chat link when a chat room exists for this session.
    const { data: chatParticipants } = await supabase
      .from('emergency_session_participants')
      .select('id')
      .eq('emergency_id', emergency_id)
      .limit(1);
    const hasLiveChat = Array.isArray(chatParticipants) && chatParticipants.length > 0;
    
    let alertText = `EMERGENCY ALERT from ${senderName}!\nType: ${incidentType}\nStatus: ${log_type}`;
    if (message) alertText += `\nUpdate: ${message}`;
    alertText += `\n\nTrack Live Location: ${trackingUrl}`;

    const imageUrl = media_path ? `${supabaseUrl}/storage/v1/object/public/emergency_media/${media_path}` : null;

    // 4. Send Notifications
    const notificationPromises = [];

    // Twilio Config
    const twilioSid = getConfig('twilio.sid');
    const twilioToken = getConfig('twilio.token');
    const twilioFrom = getConfig('twilio.from');
    const twilioClient = (twilioSid && twilioToken) ? twilio(twilioSid, twilioToken) : null;

    for (const contact of allContacts) {
      const liveChatUrl = hasLiveChat
        ? liveChatInviteJoinUrl(emergency_id, contact.name)
        : null;

      // Send SMS
      const smsTo = formatPhoneForTwilio(contact.phone);
      if (sendSms && twilioClient && smsTo) {
        let smsBody = `EMERGENCY ALERT from ${senderName}!\nIncident: ${incidentType}`;
        if (message) smsBody += `\nUpdate: ${message}`;
        smsBody += `\n\nTRACK LIVE: ${ensureHttpsUrl(trackingUrl)}`;
        if (liveChatUrl) {
          smsBody += `\n\nJOIN LIVE CHAT: ${ensureHttpsUrl(liveChatUrl)}`;
        }
        notificationPromises.push(
          twilioClient.messages.create({
            body: smsBody,
            from: twilioFrom,
            to: smsTo
          }).catch(err => console.error(`SMS failed for ${smsTo}:`, err))
        );
      }

      // Send Email
      const sgFrom = getConfig('sendgrid.from');
      if (sendEmail && sgKey && sgFrom && contact.email) {
        const msg = {
          to: contact.email,
          from: sgFrom,
          subject: `EMERGENCY ALERT: ${senderName} - ${incidentType}`,
          text: liveChatUrl
            ? `Hi ${contact.name || 'there'},\n${alertText}\n\nJOIN LIVE CHAT: ${liveChatUrl}`
            : `Hi ${contact.name || 'there'},\n${alertText}`,
          html: `
            <div style="font-family: sans-serif; padding: 20px; border: 2px solid red; border-radius: 10px; max-width: 600px;">
              <h2 style="color: red; margin-top: 0;">EMERGENCY ALERT</h2>
              <p>Hi ${contact.name || 'there'},</p>
              <p><strong>Sender:</strong> ${senderName}</p>
              <p><strong>Incident:</strong> ${incidentType}</p>
              <p><strong>Status:</strong> ${log_type}</p>
              ${message ? `<p><strong>Update:</strong> ${message}</p>` : ''}
              
              <div style="margin: 25px 0;">
                <a href="${trackingUrl}" style="background-color: red; color: white; padding: 15px 25px; text-decoration: none; border-radius: 5px; font-weight: bold; display: inline-block;">
                  VIEW LIVE TRACKING & MAP
                </a>
              </div>

              ${liveChatUrl ? `
              <div style="margin: 25px 0;">
                <a href="${liveChatUrl}" style="background-color: #1a237e; color: white; padding: 15px 25px; text-decoration: none; border-radius: 5px; font-weight: bold; display: inline-block;">
                  JOIN LIVE CHAT
                </a>
              </div>
              ` : ''}

              ${imageUrl ? `
                <p><strong>Photos:</strong></p>
                <div style="margin-bottom: 20px;">
                  <img src="${imageUrl}" style="max-width: 100%; border-radius: 5px; border: 1px solid #ddd; display: block; margin-bottom: 5px;"/>
                  <a href="${imageUrl}" style="font-size: 12px; color: #cc0000; text-decoration: underline;">
                    If image is not displaying, click here to view Photo
                  </a>
                </div>
              ` : ''}
              <hr/>
              <p style="font-size: 12px; color: #666;">This is an automated emergency notification from the Peer Support app.</p>
            </div>
          `
        };
        notificationPromises.push(
          sgMail.send(msg).catch(err => console.error(`Email failed for ${contact.email}:`, err))
        );
      }
    }

    await Promise.all(notificationPromises);
    console.log(`Successfully processed emergency log ${record.id} for ${allContacts.length} contacts.`);
    return res.status(200).send('OK');

  } catch (error) {
    console.error('Error in sendEmergencyNotification:', error);
    return res.status(500).send('Internal Server Error');
  }
});

/**
 * Notifies invited supporters to join an emergency live chat (FCM push).
 */
exports.notifyEmergencyChatInvites = functions.https.onRequest(async (req, res) => {
  if (req.method !== 'POST') {
    return res.status(405).send('Method Not Allowed');
  }

  try {
    const { sessionId, ownerName, incidentType, supporterUserIds } = req.body;
    if (!sessionId || !ownerName || !supporterUserIds?.length) {
      return res.status(400).send('Missing required fields');
    }

    const supabaseUrl = getConfig('supabase.url');
    const supabaseKey = getConfig('supabase.key');
    if (!supabaseUrl || !supabaseKey) {
      console.error('Missing Supabase configuration');
      return res.status(500).send('Configuration error');
    }

    const supabase = createClient(supabaseUrl, supabaseKey);
    const admin = require('firebase-admin');
    if (!admin.apps.length) {
      admin.initializeApp();
    }

    const { data: tokens, error } = await supabase
      .from('user_push_tokens')
      .select('token')
      .in('user_id', supporterUserIds);

    if (error) {
      console.error('Error fetching push tokens:', error);
      return res.status(500).send('Token lookup failed');
    }

    const registrationTokens = (tokens || [])
      .map((row) => row.token)
      .filter(Boolean);

    if (registrationTokens.length === 0) {
      return res.status(200).send('No push tokens registered');
    }

    const title = 'Emergency live chat';
    const body = `${ownerName} declared an emergency (${incidentType || 'Emergency'}). Tap to join the live chat.`;

    const response = await admin.messaging().sendEachForMulticast({
      tokens: registrationTokens,
      notification: { title, body },
      data: {
        type: 'emergency_chat',
        session_id: sessionId,
      },
    });

    console.log(
      `Emergency chat invites for ${sessionId}: success=${response.successCount} failure=${response.failureCount}`,
    );
    return res.status(200).send('OK');
  } catch (error) {
    console.error('Error in notifyEmergencyChatInvites:', error);
    return res.status(500).send('Internal Server Error');
  }
});
