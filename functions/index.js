const functions = require('firebase-functions');
const fetch = require('node-fetch');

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
