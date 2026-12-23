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
    apiKey: 'AIzaSyBP1GzdTm4NBXimNO1pMlvEYWWxhkPOMIc',
    appId: '1:392176018039:web:77027b00ead593de379c72',
    messagingSenderId: '392176018039',
    projectId: 'game-finder-1de8c',
    authDomain: 'game-finder-1de8c.firebaseapp.com',
    storageBucket: 'game-finder-1de8c.firebasestorage.app',
    measurementId: 'G-4XY28KZPYD',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDCLs84zEWWlcqtHMXJ7LRvZZHj6z4DwD4',
    appId: '1:392176018039:android:985d87ef41e5eb4a379c72',
    messagingSenderId: '392176018039',
    projectId: 'game-finder-1de8c',
    storageBucket: 'game-finder-1de8c.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDKZZjF_hIWfNgpzoJwQPaNxElyWHZyzYw',
    appId: '1:392176018039:ios:8138a0aa6bfe6ae3379c72',
    messagingSenderId: '392176018039',
    projectId: 'game-finder-1de8c',
    storageBucket: 'game-finder-1de8c.firebasestorage.app',
    iosBundleId: 'iq.edu.nahrain.gameFinder',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDKZZjF_hIWfNgpzoJwQPaNxElyWHZyzYw',
    appId: '1:392176018039:ios:8138a0aa6bfe6ae3379c72',
    messagingSenderId: '392176018039',
    projectId: 'game-finder-1de8c',
    storageBucket: 'game-finder-1de8c.firebasestorage.app',
    iosBundleId: 'iq.edu.nahrain.gameFinder',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBP1GzdTm4NBXimNO1pMlvEYWWxhkPOMIc',
    appId: '1:392176018039:web:c2fecbd8051cfc21379c72',
    messagingSenderId: '392176018039',
    projectId: 'game-finder-1de8c',
    authDomain: 'game-finder-1de8c.firebaseapp.com',
    storageBucket: 'game-finder-1de8c.firebasestorage.app',
    measurementId: 'G-DXX1EEK0T0',
  );
}
