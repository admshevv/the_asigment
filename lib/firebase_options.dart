import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    throw UnsupportedError(
      'DefaultFirebaseOptions are only configured for web. '
      'Register an Android app in the Firebase console to add it.',
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAw7TMh7gs_OpPido7ZiIfph81wucPMLNc',
    appId: '1:332260872714:web:6e73a7f2adcb8ddc5d45f3',
    messagingSenderId: '332260872714',
    projectId: 'shevv-39b3c',
    authDomain: 'shevv-39b3c.firebaseapp.com',
    storageBucket: 'shevv-39b3c.firebasestorage.app',
    measurementId: 'G-KP33L0DYBV',
  );
}
