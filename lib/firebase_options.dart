import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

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

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC93VSWSFFAbtEPPlBOK85cjAn3OU1Umlo',
    appId: '1:169892981672:web:fce23d9a073598d4958b9d',
    messagingSenderId: '169892981672',
    projectId: 'smartvegis-project-50c12',
    authDomain: 'smartvegis-project-50c12.firebaseapp.com',
    storageBucket: 'smartvegis-project-50c12.firebasestorage.app',
    measurementId: 'G-JBYTVZ8SK9',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCX2BmausGb1FZh9DjtH33KlwY01An2RTs',
    appId: '1:169892981672:android:737233f514a79714958b9d',
    messagingSenderId: '169892981672',
    projectId: 'smartvegis-project-50c12',
    storageBucket: 'smartvegis-project-50c12.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCX2BmausGb1FZh9DjtH33KlwY01An2RTs',
    appId: '1:169892981672:ios:placeholder', // IOS Placeholder
    messagingSenderId: '169892981672',
    projectId: 'smartvegis-project-50c12',
    storageBucket: 'smartvegis-project-50c12.firebasestorage.app',
    iosClientId: '169892981672-5dgngr8fr061kd790sieki1l254ahgll.apps.googleusercontent.com',
    iosBundleId: 'com.smartvegis.app',
  );
}
