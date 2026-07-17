import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:peer_support_mlmv/pages/emergency/model/emergency_plan.dart';
import 'package:peer_support_mlmv/pages/emergency/util/emergency_live_chat_contacts.dart';
import 'package:peer_support_mlmv/util/env.dart';
import 'package:flutter/foundation.dart';

class EmergencyNotificationService {
  
  static Future<void> sendEmergencyAlert({
    required String senderName,
    required String incidentType,
    required String logType,
    String? message,
    List<String>? imageUrls,
    required String trackingUrl,
    required List<EmergencyContact> contacts,
    bool showTrackingUrl = true,
    bool sendSms = true,
    bool sendEmail = true,
    bool includeLiveChatLink = false,
    /// When set with [includeLiveChatLink], each contact gets a personalized
    /// guest chat URL that includes their name.
    String? liveChatSessionId,
    /// Contacts who should receive the live chat link. If null, all [contacts]
    /// receive it when [includeLiveChatLink] is true.
    List<EmergencyContact>? liveChatContacts,
  }) async {
    debugPrint('[NotificationService] STARTING sendEmergencyAlert');
    debugPrint('[NotificationService] Sender: $senderName, Type: $incidentType, Contacts Count: ${contacts.length}');
    debugPrint(
      '[NotificationService] includeLiveChatLink: $includeLiveChatLink, '
      'session: $liveChatSessionId',
    );
    
    if (contacts.isEmpty) {
      debugPrint('[NotificationService] ABORTING: No emergency contacts found.');
      return;
    }

    debugPrint('[NotificationService] TWILIO_SID Present: ${TWILIO_SID.isNotEmpty}');
    debugPrint('[NotificationService] SENDGRID_KEY Present: ${SENDGRID_API_KEY.isNotEmpty}');
    debugPrint('[NotificationService] sendSms: $sendSms, sendEmail: $sendEmail');

    // TODO: Re-enable with Twilio SMS sending.
    // String smsText = "EMERGENCY ALERT from $senderName!\nIncident: $incidentType";
    // if (showTrackingUrl) {
    //   smsText += "\n\nTRACK LIVE: $trackingUrl";
    // }

    final List<Future> requests = [];
    final liveChatKeys = liveChatContacts == null
        ? null
        : {
            for (final c in liveChatContacts)
              _contactKey(c),
          };

    for (final contact in contacts) {
      debugPrint('[NotificationService] Processing contact: ${contact.name}');

      final includeChatForContact = includeLiveChatLink &&
          liveChatSessionId != null &&
          liveChatSessionId.isNotEmpty &&
          (liveChatKeys == null || liveChatKeys.contains(_contactKey(contact)));

      final liveChatUrl = includeChatForContact
          ? liveChatInviteWebUrl(liveChatSessionId, contactName: contact.name)
          : null;

      if (liveChatUrl != null) {
        debugPrint(
          '[NotificationService] Live chat invite for ${contact.name}:\n  $liveChatUrl',
        );
      }
      
      // TODO: Re-enable Twilio SMS sending when ready.
      // if (sendSms && contact.phone.isNotEmpty && TWILIO_SID.isNotEmpty) {
      //   var smsBody = 'Hi ${contact.name},\n$smsText';
      //   if (liveChatUrl != null) {
      //     smsBody += '\n\nJOIN LIVE CHAT: $liveChatUrl';
      //     debugPrint(
      //       '[NotificationService] SMS to ${contact.phone} INCLUDES live chat link',
      //     );
      //   } else {
      //     debugPrint(
      //       '[NotificationService] SMS to ${contact.phone} has NO live chat link',
      //     );
      //   }
      //   debugPrint('[NotificationService] Queueing SMS to: ${contact.phone} (Length: ${smsBody.length})');
      //   requests.add(_sendSms(contact.phone, smsBody));
      // } else {
      //   debugPrint(
      //     '[NotificationService] Skipping SMS for ${contact.name}: '
      //     '${!sendSms ? 'SMS disabled' : contact.phone.isEmpty ? 'No Phone' : 'No Twilio SID'}',
      //   );
      // }
      debugPrint(
        '[NotificationService] SMS disabled temporarily (Twilio send commented out) for ${contact.name}',
      );

      if (sendEmail && contact.email.isNotEmpty && SENDGRID_API_KEY.isNotEmpty) {
        debugPrint('[NotificationService] Queueing Email to: ${contact.email}');
        if (liveChatUrl != null) {
          debugPrint(
            '[NotificationService] Email to ${contact.email} INCLUDES live chat link',
          );
        }
        requests.add(_sendEmail(
          to: contact.email,
          contactName: contact.name,
          senderName: senderName,
          incidentType: incidentType,
          logType: logType,
          message: message,
          imageUrls: imageUrls,
          trackingUrl: trackingUrl,
          showTrackingUrl: showTrackingUrl,
          liveChatUrl: liveChatUrl,
        ));
      } else {
        debugPrint(
          '[NotificationService] Skipping Email for ${contact.name}: '
          '${!sendEmail ? 'Email disabled' : contact.email.isEmpty ? 'No Email' : 'No SendGrid Key'}',
        );
      }
    }

    debugPrint('[NotificationService] Awaiting ${requests.length} async requests...');
    await Future.wait(requests);
    debugPrint('[NotificationService] FINISHED all requests.');
  }

  static String _contactKey(EmergencyContact contact) {
    final email = normalizeContactEmail(contact.email);
    if (email.isNotEmpty) return email;
    return '${contact.name}|${normalizeContactPhone(contact.phone)}';
  }

  // TODO: Re-enable Twilio SMS sending when ready.
  // static Future<void> _sendSms(String to, String body) async {
  //   final url = Uri.parse('https://api.twilio.com/2010-04-01/Accounts/$TWILIO_SID/Messages.json');
  //
  //   try {
  //     debugPrint('[Twilio] Sending POST request to $url');
  //     final response = await http.post(
  //       url,
  //       headers: {
  //         'Authorization': 'Basic ${base64Encode(utf8.encode('$TWILIO_SID:$TWILIO_AUTH_TOKEN'))}',
  //         'Content-Type': 'application/x-www-form-urlencoded',
  //       },
  //       body: {
  //         'From': TWILIO_FROM_NUMBER,
  //         'To': to,
  //         'Body': body,
  //       },
  //     );
  //
  //     debugPrint('[Twilio] Response Status: ${response.statusCode}');
  //     if (response.statusCode != 201) {
  //       debugPrint('[Twilio] Error Body: ${response.body}');
  //     } else {
  //       debugPrint('[Twilio] SUCCESS: SMS sent to $to');
  //     }
  //   } catch (e) {
  //     debugPrint('[Twilio] CRITICAL EXCEPTION: $e');
  //   }
  // }

  static Future<void> _sendEmail({
    required String to,
    required String contactName,
    required String senderName,
    required String incidentType,
    required String logType,
    String? message,
    required String trackingUrl,
    List<String>? imageUrls,
    bool showTrackingUrl = true,
    String? liveChatUrl,
  }) async {
    final url = Uri.parse('https://api.sendgrid.com/v3/mail/send');
    debugPrint('[SendGrid] Sending Email to: $to');
    
    String imagesHtml = '';
    if (imageUrls != null && imageUrls.isNotEmpty) {
      imagesHtml = '<p><strong>Photos:</strong></p><div style="display: flex; flex-wrap: wrap; gap: 10px;">';
      for (int i = 0; i < imageUrls.length; i++) {
        final imageUrl = imageUrls[i];
        imagesHtml += '''
          <div style="margin-bottom: 20px;">
            <img src="$imageUrl" style="max-width: 100%; border-radius: 5px; border: 1px solid #ddd; display: block; margin-bottom: 5px;"/>
            <a href="$imageUrl" style="font-size: 12px; color: #cc0000; text-decoration: underline;">
              If image is not displaying, click here to view Photo ${i + 1}
            </a>
          </div>
        ''';
      }
      imagesHtml += '</div>';
    }

    final htmlContent = '''
      <div style="font-family: sans-serif; padding: 20px; border: 2px solid red; border-radius: 10px; max-width: 600px;">
        <h2 style="color: red; margin-top: 0;">EMERGENCY ALERT</h2>
        <p>Hi $contactName,</p>
        <p><strong>Sender:</strong> $senderName</p>
        <p><strong>Incident:</strong> $incidentType</p>
        <p><strong>Status:</strong> $logType</p>
        ${message != null ? "<p><strong>Update:</strong> $message</p>" : ""}
        
        ${showTrackingUrl ? '''
        <div style="margin: 25px 0;">
          <a href="$trackingUrl" style="background-color: red; color: white; padding: 15px 25px; text-decoration: none; border-radius: 5px; font-weight: bold; display: inline-block;">
            VIEW LIVE TRACKING & MAP
          </a>
        </div>
        ''' : ''}

        ${liveChatUrl != null ? '''
        <div style="margin: 25px 0;">
          <a href="$liveChatUrl" style="background-color: #1a237e; color: white; padding: 15px 25px; text-decoration: none; border-radius: 5px; font-weight: bold; display: inline-block;">
            JOIN LIVE CHAT
          </a>
        </div>
        ''' : ''}

        $imagesHtml
        <hr/>
        <p style="font-size: 12px; color: #666;">This is an automated emergency notification from the Peer Support app.</p>
      </div>
    ''';

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $SENDGRID_API_KEY',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'personalizations': [
            {
              'to': [{'email': to}]
            }
          ],
          'from': {'email': SENDGRID_FROM_EMAIL},
          'subject': 'EMERGENCY ALERT: $senderName - $incidentType',
          'content': [
            {
              'type': 'text/html',
              'value': htmlContent,
            }
          ]
        }),
      );

      debugPrint('[SendGrid] Response Status: ${response.statusCode}');
      if (response.statusCode != 202) {
        debugPrint('[SendGrid] Error Body: ${response.body}');
      } else {
        debugPrint('[SendGrid] SUCCESS: Email sent to $to');
      }
    } catch (e) {
      debugPrint('[SendGrid] CRITICAL EXCEPTION: $e');
    }
  }
}
