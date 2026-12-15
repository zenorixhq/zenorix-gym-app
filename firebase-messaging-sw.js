importScripts('https://www.gstatic.com/firebasejs/10.14.1/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.14.1/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyDeAGdzvMLC-pYRTPOtzej5gfTxxDzcZt0',
  authDomain: 'unit45-gym-app.firebaseapp.com',
  projectId: 'unit45-gym-app',
  storageBucket: 'unit45-gym-app.firebasestorage.app',
  messagingSenderId: '917955954230',
  appId: '1:917955954230:android:2ba21d4bb396a732affa97',
});

const messaging = firebase.messaging();
messaging.onBackgroundMessage((payload) => {
  const title = payload?.notification?.title || 'Unit 45 Fitness';
  const options = {
    body: payload?.notification?.body || '',
    icon: 'icons/Icon-192.png',
  };
  self.registration.showNotification(title, options);
});
