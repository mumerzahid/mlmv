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

const messaging = firebase.messaging();

self.addEventListener('install', event => {
  self.skipWaiting();
});

self.addEventListener('activate', event => {
  event.waitUntil(self.clients.claim());
});

// messaging.onMessage((payload) => {
//   console.log('[firebase-messaging-sw.js] Received foreground message', payload);

//   self.registration.showNotification("New Message", {
//     body: "You have a new message.",
//     icon: '/favicon-yinyang.png',
//     badge: '/favicon-yinyang.png',
//     image: '/favicon-yinyang.png',
//     data: { channel_id: payload.data.channel_id }
//   });
// });

messaging.onBackgroundMessage((payload) => {
  console.log('[firebase-messaging-sw.js] Received background message', payload);

  self.registration.showNotification("New Message", {
    body: "You have a new message.",
    icon: '/favicon-yinyang.png',
    badge: '/favicon-yinyang.png',
    image: '/favicon-yinyang.png',
    data: { channel_id: payload.data.channel_id }
  });
});

self.addEventListener('notificationclick', function (event) {
  console.log('Notification click received: ', event);

  const origin = event.target.location.origin;
  const channelId = event.notification.data.channel_id;
  const numericChannelId = channelId.split('-')[1];
  const chatUrl = `${origin}/#/chats/${numericChannelId}`;

  event.preventDefault();
  event.notification.close(); // Android needs explicit close.

  event.waitUntil(
    self.clients.matchAll({ type: 'all', includeUncontrolled: true }).then(clientList => {
      console.log('Updated client list:', clientList);

      for (const client of clientList) {
        console.log('Checking client:', client.url);

        console.log('Found a matching client:', client.url);
        console.log('Redirecting client:', chatUrl);
        client.postMessage({
          action: 'redirect-from-notificationclick',
          url: chatUrl,
        })
        return client.focus();
      }

      console.log('No matching client found, opening new window for:', chatUrl);
      if (self.clients.openWindow) {
        return self.clients.openWindow(chatUrl);
      }
    })
  );
});
