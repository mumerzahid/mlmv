// =============================================================================
// IMPORTANT: addEventListener is overridden BEFORE Firebase scripts are loaded.
// The Firebase Messaging SDK (v8) registers its own 'notificationclick' handler
// during firebase.messaging() initialisation, which unconditionally calls
// clients.openWindow() — opening a new tab every time a notification is tapped.
// By overriding self.addEventListener we silently drop Firebase's handler and
// keep only ours, which focuses the existing tab instead.
// =============================================================================

const _realAddEventListener = self.addEventListener.bind(self);

// Intercept registrations during Firebase SDK initialisation.
self.addEventListener = function (type, listener, options) {
  if (type === 'notificationclick' || type === 'push') {
    // Drop Firebase's built-in handlers — we register our own below.
    console.log('[SW] Intercepted Firebase addEventListener for:', type);
    return;
  }
  return _realAddEventListener(type, listener, options);
};

// Intercept direct self.onnotificationclick / self.onpush assignments
Object.defineProperty(self, 'onnotificationclick', {
  configurable: true,
  enumerable: true,
  get: function () { return undefined; },
  set: function (listener) {
    console.log('[SW] Intercepted Firebase direct assignment for: notificationclick');
  }
});

Object.defineProperty(self, 'onpush', {
  configurable: true,
  enumerable: true,
  get: function () { return undefined; },
  set: function (listener) {
    console.log('[SW] Intercepted Firebase direct assignment for: push');
  }
});

// ---- Load Firebase (its notificationclick / push handlers are now blocked) ----
importScripts('https://www.gstatic.com/firebasejs/8.10.1/firebase-app.js');
importScripts('https://www.gstatic.com/firebasejs/8.10.1/firebase-messaging.js');

firebase.initializeApp({
  apiKey: "AIzaSyAVMR-bWuV2FfxS9pkj26NBITcF2W8n5d4",
  authDomain: "peer-support-mlmv.firebaseapp.com",
  projectId: "peer-support-mlmv",
  storageBucket: "peer-support-mlmv.appspot.com",
  messagingSenderId: "457993106243",
  appId: "1:457993106243:web:a3f1b7c8c2b6db3d9975f6"
});

// Initialise messaging so the Flutter firebase_messaging package can obtain
// FCM tokens. Do NOT call onBackgroundMessage() — that would re-register the
// problematic handler.
const messaging = firebase.messaging();

// =============================================================================
// Register our own listeners using the real addEventListener.
// We keep the public self.addEventListener and self.on* overrides active
// permanently to guarantee Firebase SDK can never register its handlers.
// =============================================================================

_realAddEventListener('install', function (event) {
  // Activate the new service worker immediately without waiting for old tabs
  // to close, so the updated notificationclick handler takes effect right away.
  self.skipWaiting();
});

_realAddEventListener('activate', function (event) {
  // Claim all open clients so this service worker controls them immediately.
  event.waitUntil(self.clients.claim());
});

// Handle show-notification messages posted from the Flutter app (foreground).
_realAddEventListener('message', function (event) {
  console.log('[SW] Received message event:', event.data);
  if (event.data && event.data.action === 'show-notification') {
    const { title, body, data } = event.data;
    console.log('[SW] Showing foreground notification:', title);
    self.registration.showNotification(title || 'New Message', {
      body: body || 'You have a new message.',
      icon: '/favicon-yinyang.png',
      badge: '/favicon-yinyang.png',
      data: data || {},
    });
  }
});

// ---- Helper functions -------------------------------------------------------

function normalizeChannelId(channelId) {
  if (!channelId) return null;
  if (channelId.includes(':')) {
    return channelId.split(':').pop();
  }
  return channelId;
}

function isEmergencyNotificationData(data) {
  if (!data) return false;
  if (data.type === 'emergency_chat') return true;
  const normalized = normalizeChannelId(data.channel_id);
  return normalized && normalized.startsWith('emergency-');
}

function emergencySessionIdFromData(data) {
  if (data.session_id) return data.session_id;
  const normalized = normalizeChannelId(data.channel_id);
  if (normalized && normalized.startsWith('emergency-')) {
    return normalized.slice('emergency-'.length);
  }
  return '';
}

// Returns a full URL (origin + path) for in-app navigation, e.g. /chats/5
function notificationUrlFromData(data, origin) {
  if (isEmergencyNotificationData(data)) {
    const sessionId = emergencySessionIdFromData(data);
    const query = sessionId
      ? '?notification=emergency_chat&session_id=' + encodeURIComponent(sessionId)
      : '?notification=emergency_chat';
    return origin + '/emergency' + query;
  }

  const normalized = normalizeChannelId(data.channel_id);
  if (!normalized) return null;

  if (normalized.startsWith('chat-')) {
    const chatId = normalized.slice('chat-'.length);
    return origin + '/chats/' + chatId;
  }

  return null;
}

// ---- Background push handler ------------------------------------------------
// We use a raw 'push' listener (not messaging.onBackgroundMessage) so that we
// are the sole handler — Firebase's version was already dropped above.

_realAddEventListener('push', function (event) {
  var payload = {};
  try {
    payload = event.data ? event.data.json() : {};
  } catch (e) {
    console.warn('[firebase-messaging-sw.js] Failed to parse push payload', e);
  }

  console.log('[firebase-messaging-sw.js] Received background push', payload);

  var data = payload.data || {};
  var isEmergency = isEmergencyNotificationData(data);
  var title =
    (payload.notification && payload.notification.title) ||
    (isEmergency ? 'Emergency live chat' : 'New Message');
  var body =
    (payload.notification && payload.notification.body) ||
    (isEmergency ? 'Tap to join the live chat.' : 'You have a new message.');

  event.waitUntil(
    self.registration.showNotification(title, {
      body: body,
      icon: '/favicon-yinyang.png',
      badge: '/favicon-yinyang.png',
      data: data,
    })
  );
});

// ---- Notification click handler ---------------------------------------------
// Focus the existing open tab and tell Flutter to navigate in-app.
// Only open a new window if no tab is already open.

_realAddEventListener('notificationclick', function (event) {
  console.log('[SW] notificationclick fired', event.notification.data);

  var data = event.notification.data || {};
  var origin = self.location.origin;
  var targetUrl = notificationUrlFromData(data, origin);

  event.preventDefault();
  event.notification.close();

  if (!targetUrl) {
    console.warn('[SW] notificationclick: no routable URL in notification data', data);
    return;
  }

  event.waitUntil(
    self.clients.matchAll({ type: 'window', includeUncontrolled: true }).then(function (clientList) {
      console.log('[SW] notificationclick: ' + clientList.length + ' client(s) found, target=' + targetUrl);

      // Reuse the first existing window — focus it and tell Flutter where to go.
      for (var i = 0; i < clientList.length; i++) {
        var client = clientList[i];
        console.log('[SW] Client URL:', client.url);
        console.log('[SW] Client focused:', client.focused);
        if ('focus' in client) {
          console.log('[SW] Focusing existing client and sending redirect');
          return client.focus().then(function () {
            client.postMessage({
              action: 'redirect-from-notificationclick',
              url: targetUrl,
            });
          });
        }
      }

      // No window is open — open a new one as a last resort.
      console.log('[SW] No existing client found, opening new window:', targetUrl);
      return self.clients.openWindow(targetUrl);
    })
  );
});

