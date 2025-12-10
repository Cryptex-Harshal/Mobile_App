import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      default:
        throw UnsupportedError('DefaultFirebaseOptions are not supported for this platform.');
    }
  }

  // Web configuration (filled from your project - replace placeholders if needed)
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAK-GERCWjpIThB2pI4qJuv11Rb0NfDs1k',
    authDomain: 'contest-app-75e6c.firebaseapp.com',
    projectId: 'contest-app-75e6c',
    storageBucket: 'contest-app-75e6c.firebasestorage.app',
    messagingSenderId: '15458963901',
    appId: '1:15458963901:web:REPLACE_WITH_REAL_ID',
    measurementId: 'G-REPLACE_ME',
  );

  // Android configuration (from google-services.json)
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAK-GERCWjpIThB2pI4qJuv11Rb0NfDs1k',
    appId: '1:15458963901:android:ad3bdd99ef30b047a282d4',
    messagingSenderId: '15458963901',
    projectId: 'contest-app-75e6c',
    storageBucket: 'contest-app-75e6c.firebasestorage.app',
  );

  // iOS / macOS - fill from GoogleService-Info.plist if available
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: '',
    appId: '',
    messagingSenderId: '',
    projectId: '',
    storageBucket: '',
    iosBundleId: '',
  );

  static const FirebaseOptions macos = ios;
}