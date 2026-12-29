/* eslint-disable no-undef */
// Rankearn Firebase Cloud Messaging Background Service Worker (Web Push)
// Requires a Web Push VAPID key in Firebase Console -> Cloud Messaging -> Web Push certificates
// to receive FCM tokens on web via FirebaseMessaging.instance.getToken(vapidKey: ...).

importScripts('https://www.gstatic.com/firebasejs/10.12.2/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.12.2/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyB_Z5m1DwNSIXO0CsIienzILWXJ7a8R718',
  appId: '1:884271494365:web:5312788910abcd21',
  messagingSenderId: '884271494365',
  projectId: 'rankearn',
  authDomain: 'rankearn.firebaseapp.com',
  storageBucket: 'rankearn.firebasestorage.app',
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  const notif = payload.notification || {};
  const data = payload.data || {};
  const title = notif.title || data.title || 'Rankearn Alert';
  const body = notif.body || data.message || data.body || '';
  const actionUrl = data.action_url || data.actionUrl || '/';
  const image = notif.image || data.image_url || data.imageUrl || undefined;

  self.registration.showNotification(title, {
    body,
    icon: '/favicon.png',
    badge: '/favicon.png',
    image,
    data: { actionUrl },
  });
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  const targetUrl = (event.notification.data && event.notification.data.actionUrl) || '/';

  event.waitUntil(
    clients.matchAll({ type: 'window', includeUncontrolled: true }).then((windowClients) => {
      for (const client of windowClients) {
        if ('focus' in client) {
          client.focus();
          if (targetUrl && targetUrl !== '/' && 'navigate' in client && targetUrl.startsWith('http')) {
            return client.navigate(targetUrl);
          }
          return client;
        }
      }
      if (clients.openWindow) {
        return clients.openWindow(targetUrl.startsWith('http') ? targetUrl : '/');
      }
    })
  );
});
