import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Configured for your project: textiles-85c65
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAg5sQCbTixMg47A7utjk8OshbY8HMJlsI',
    appId: '1:916649750296:android:e2b4d71973e7d6e037f86d',
    messagingSenderId: '916649750296',
    projectId: 'textiles-85c65',
    storageBucket: 'textiles-85c65.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBQ_Gv7SKodwB_Osr71Xu-Q7l5qPmZl_tM',
    appId: '1:916649750296:web:35c956a6d07ac50f37f86d',
    messagingSenderId: '916649750296',
    projectId: 'textiles-85c65',
    storageBucket: 'textiles-85c65.firebasestorage.app',
    iosBundleId: 'com.textiles.textiles',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBQ_Gv7SKodwB_Osr71Xu-Q7l5qPmZl_tM',
    appId: '1:916649750296:web:35c956a6d07ac50f37f86d',
    messagingSenderId: '916649750296',
    projectId: 'textiles-85c65',
    authDomain: 'textiles-85c65.firebaseapp.com',
    storageBucket: 'textiles-85c65.firebasestorage.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBQ_Gv7SKodwB_Osr71Xu-Q7l5qPmZl_tM',
    appId: '1:916649750296:web:35c956a6d07ac50f37f86d',
    messagingSenderId: '916649750296',
    projectId: 'textiles-85c65',
    storageBucket: 'textiles-85c65.firebasestorage.app',
    iosBundleId: 'com.textiles.textiles',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBQ_Gv7SKodwB_Osr71Xu-Q7l5qPmZl_tM',
    appId: '1:916649750296:web:35c956a6d07ac50f37f86d',
    messagingSenderId: '916649750296',
    projectId: 'textiles-85c65',
    authDomain: 'textiles-85c65.firebaseapp.com',
    storageBucket: 'textiles-85c65.firebasestorage.app',
  );
}
