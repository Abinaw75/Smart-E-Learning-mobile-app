import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// Default `FirebaseOptions` for use with your Firebase apps.
class DefaultFirebaseOptions {
  /// This is a template. Replace with your actual Firebase options from
  /// Google Cloud Console. You can get these by running:
  /// flutter pub global activate flutterfire_cli && flutterfire configure
  static FirebaseOptions get currentPlatform => web;

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCZgJKWFpHRKtTI-Tpd1PhMcjk0jMrfJbM',
    appId: '1:933978487933:web:c23af5f54bc61342d4c514',
    messagingSenderId: '933978487933',
    projectId: 'smart-elearning-app',
    authDomain: 'smart-elearning-app.firebaseapp.com',
    storageBucket: 'smart-elearning-app.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_ANDROID_API_KEY',
    appId: 'YOUR_ANDROID_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'your_project_id',
    databaseURL: 'https://your_project_id.firebaseio.com',
    storageBucket: 'your_project_id.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: 'YOUR_IOS_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'your_project_id',
    databaseURL: 'https://your_project_id.firebaseio.com',
    iosBundleId: 'com.smartelearning.app',
    storageBucket: 'your_project_id.appspot.com',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'YOUR_MACOS_API_KEY',
    appId: 'YOUR_MACOS_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'your_project_id',
    databaseURL: 'https://your_project_id.firebaseio.com',
    iosBundleId: 'com.smartelearning.app',
    storageBucket: 'your_project_id.appspot.com',
  );
}
