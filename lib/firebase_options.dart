import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBd_KeWqvl6wNp8gQFjdBIPe9YHdjLmVOA',
    appId: '1:932001985999:android:9444bcec45b675a79b8eba',
    messagingSenderId: '932001985999',
    projectId: 'muslim-calendar-8202b',
    storageBucket: 'muslim-calendar-8202b.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDCGMVqEgYVFzxdrK5zXDoMi9Q_voamOEg',
    appId: '1:932001985999:ios:863b2c638951d2c69b8eba',
    messagingSenderId: '932001985999',
    projectId: 'muslim-calendar-8202b',
    storageBucket: 'muslim-calendar-8202b.firebasestorage.app',
    iosBundleId: 'com.muslim-calendar-app',
  );

  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }
}
