import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCAeL01n7YzYuucMTdmmhHdtv-WaJFkacw',
    appId: '1:549977058907:web:6e1844b601f33945e2d97e',
    messagingSenderId: '549977058907',
    projectId: 'gitaguide-10c6b',
    authDomain: 'gitaguide-10c6b.firebaseapp.com',
    storageBucket: 'gitaguide-10c6b.firebasestorage.app',
    databaseURL: 'https://gitaguide-10c6b-default-rtdb.asia-southeast1.firebasedatabase.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCAeL01n7YzYuucMTdmmhHdtv-WaJFkacw',
    appId: '1:549977058907:android:5b6926c601f33945e2d97e',
    messagingSenderId: '549977058907',
    projectId: 'gitaguide-10c6b',
    storageBucket: 'gitaguide-10c6b.firebasestorage.app',
    databaseURL: 'https://gitaguide-10c6b-default-rtdb.asia-southeast1.firebasedatabase.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCAeL01n7YzYuucMTdmmhHdtv-WaJFkacw',
    appId: '1:549977058907:ios:6e1844b601f33945e2d97e',
    messagingSenderId: '549977058907',
    projectId: 'gitaguide-10c6b',
    storageBucket: 'gitaguide-10c6b.firebasestorage.app',
    iosBundleId: 'com.example.gitaguide',
    databaseURL: 'https://gitaguide-10c6b-default-rtdb.asia-southeast1.firebasedatabase.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCAeL01n7YzYuucMTdmmhHdtv-WaJFkacw',
    appId: '1:549977058907:ios:6e1844b601f33945e2d97e',
    messagingSenderId: '549977058907',
    projectId: 'gitaguide-10c6b',
    storageBucket: 'gitaguide-10c6b.firebasestorage.app',
    iosBundleId: 'com.example.gitaguide',
    databaseURL: 'https://gitaguide-10c6b-default-rtdb.asia-southeast1.firebasedatabase.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCAeL01n7YzYuucMTdmmhHdtv-WaJFkacw',
    appId: '1:549977058907:web:6e1844b601f33945e2d97e',
    messagingSenderId: '549977058907',
    projectId: 'gitaguide-10c6b',
    authDomain: 'gitaguide-10c6b.firebaseapp.com',
    storageBucket: 'gitaguide-10c6b.firebasestorage.app',
    databaseURL: 'https://gitaguide-10c6b-default-rtdb.asia-southeast1.firebasedatabase.app',
  );
}
