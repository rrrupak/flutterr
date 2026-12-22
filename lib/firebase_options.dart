import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase options for project `the-mobile-chapter-app` (fetched via Firebase CLI).
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are configured for Web and Android only.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAtiDnyEgnc_fG1GYVtlAayoJBfnrhfTDk',
    appId: '1:546780907075:web:2fa9a24ca57b4b323536f6',
    messagingSenderId: '546780907075',
    projectId: 'the-mobile-chapter-app',
    authDomain: 'the-mobile-chapter-app.firebaseapp.com',
    storageBucket: 'the-mobile-chapter-app.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyByYEwaZ7fhwpyNO2uWpOTrVcXL5txabbg',
    appId: '1:546780907075:android:56bb24beaf89cb043536f6',
    messagingSenderId: '546780907075',
    projectId: 'the-mobile-chapter-app',
    storageBucket: 'the-mobile-chapter-app.firebasestorage.app',
  );
}
