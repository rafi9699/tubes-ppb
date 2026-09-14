// ignore_for_file: type=lint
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
    apiKey: 'AIzaSyA_goVNgubJobFAoeMfPhFCuTK6z98LxW8',
    appId: '1:945129710654:web:634d7f4b4da62c4411dd6f',
    messagingSenderId: '945129710654',
    projectId: 'streammatch-2e698',
    authDomain: 'streammatch-2e698.firebaseapp.com',
    storageBucket: 'streammatch-2e698.firebasestorage.app',
    measurementId: 'G-8MG4E7127W',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBxppgiuE0EW3tZpDLFE0T6SZqoLb3XKSo',
    appId: '1:945129710654:android:9553b55a36a878b211dd6f',
    messagingSenderId: '945129710654',
    projectId: 'streammatch-2e698',
    storageBucket: 'streammatch-2e698.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCLypR550b-9v6-ecS9TmTkWRwEUCUcNnI',
    appId: '1:945129710654:ios:ef95a6831b6d7fb211dd6f',
    messagingSenderId: '945129710654',
    projectId: 'streammatch-2e698',
    storageBucket: 'streammatch-2e698.firebasestorage.app',
    iosBundleId: 'com.example.streammatch',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCLypR550b-9v6-ecS9TmTkWRwEUCUcNnI',
    appId: '1:945129710654:ios:ef95a6831b6d7fb211dd6f',
    messagingSenderId: '945129710654',
    projectId: 'streammatch-2e698',
    storageBucket: 'streammatch-2e698.firebasestorage.app',
    iosBundleId: 'com.example.streammatch',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyA_goVNgubJobFAoeMfPhFCuTK6z98LxW8',
    appId: '1:945129710654:web:9fe4b049617def0411dd6f',
    messagingSenderId: '945129710654',
    projectId: 'streammatch-2e698',
    authDomain: 'streammatch-2e698.firebaseapp.com',
    storageBucket: 'streammatch-2e698.firebasestorage.app',
    measurementId: 'G-HTHN14HXSF',
  );
}
