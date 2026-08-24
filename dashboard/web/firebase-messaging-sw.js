importScripts('https://www.gstatic.com/firebasejs/11.9.1/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/11.9.1/firebase-messaging-compat.js');
importScripts('/firebase-config.js');

if (self.firebaseConfig) {
  firebase.initializeApp(self.firebaseConfig);
  firebase.messaging();
}
