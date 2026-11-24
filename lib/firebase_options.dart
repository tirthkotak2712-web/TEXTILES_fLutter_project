import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Configured for your project: textiles-30534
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
    apiKey: 'AIzaSyBXrPBNEy9FffTSUzgo4mkHxtdkpr0PdYs',
    appId: '1:2817293457:android:e8aa316f458984d3731330',
    messagingSenderId: '2817293457',
    projectId: 'textiles-30534',
    storageBucket: 'textiles-30534.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBXrPBNEy9FffTSUzgo4mkHxtdkpr0PdYs',
    appId: '1:2817293457:android:e8aa316f458984d3731330',
    messagingSenderId: '2817293457',
    projectId: 'textiles-30534',
    storageBucket: 'textiles-30534.firebasestorage.app',
    iosBundleId: 'com.textiles.textiles',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBXrPBNEy9FffTSUzgo4mkHxtdkpr0PdYs',
    appId: '1:2817293457:android:e8aa316f458984d3731330',
    messagingSenderId: '2817293457',
    projectId: 'textiles-30534',
    authDomain: 'textiles-30534.firebaseapp.com',
    storageBucket: 'textiles-30534.firebasestorage.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBXrPBNEy9FffTSUzgo4mkHxtdkpr0PdYs',
    appId: '1:2817293457:android:e8aa316f458984d3731330',
    messagingSenderId: '2817293457',
    projectId: 'textiles-30534',
    storageBucket: 'textiles-30534.firebasestorage.app',
    iosBundleId: 'com.textiles.textiles',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBXrPBNEy9FffTSUzgo4mkHxtdkpr0PdYs',
    appId: '1:2817293457:android:e8aa316f458984d3731330',
    messagingSenderId: '2817293457',
    projectId: 'textiles-30534',
    authDomain: 'textiles-30534.firebaseapp.com',
    storageBucket: 'textiles-30534.firebasestorage.app',
  );
}
