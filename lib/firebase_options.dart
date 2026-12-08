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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDMMYSSDWvWWXJC9B8XUIYnONuA10QooYs',
    appId: '1:965225413342:android:cf064a8daadfc2cd5aa04f',
    messagingSenderId: '965225413342',
    projectId: 'campuscare-f786a',
    storageBucket: 'campuscare-f786a.firebasestorage.app',
  );
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDxFHzWJ9ALCxPdJ9ueWv6MrUroc-GiUh4',
    appId: '1:965225413342:web:a291403e62dea76c5aa04f',
    messagingSenderId: '965225413342',
    projectId: 'campuscare-f786a',
    authDomain: 'campuscare-f786a.firebaseapp.com',
    storageBucket: 'campuscare-f786a.firebasestorage.app',
    measurementId: 'G-9X8V5VS6K3',
  );
}
