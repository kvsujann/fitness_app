// ============================================================
// FIREBASE CONFIGURATION — fitai-app-befde (production)
// ============================================================

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyB-oYZcTv4RnXWvQyHZJhQYHCi2kKnNMBA',
    appId: '1:1026290971043:web:ea2e50fe8188fdc3fbaa16',
    messagingSenderId: '1026290971043',
    projectId: 'fitai-app-befde',
    authDomain: 'fitai-app-befde.firebaseapp.com',
    storageBucket: 'fitai-app-befde.firebasestorage.app',
    measurementId: 'G-WFR483YV54',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB-oYZcTv4RnXWvQyHZJhQYHCi2kKnNMBA',
    appId: '1:1026290971043:android:ea2e50fe8188fdc3fbaa16',
    messagingSenderId: '1026290971043',
    projectId: 'fitai-app-befde',
    storageBucket: 'fitai-app-befde.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyB-oYZcTv4RnXWvQyHZJhQYHCi2kKnNMBA',
    appId: '1:1026290971043:ios:ea2e50fe8188fdc3fbaa16',
    messagingSenderId: '1026290971043',
    projectId: 'fitai-app-befde',
    storageBucket: 'fitai-app-befde.firebasestorage.app',
    iosBundleId: 'com.fitai.fitnessAiApp',
  );
}
