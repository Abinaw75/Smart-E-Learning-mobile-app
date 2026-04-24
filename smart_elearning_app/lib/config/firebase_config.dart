import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'firebase_options.dart';

/// Initialize Firebase for the application
Future<void> initializeFirebase() async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Enable offline persistence for Firestore (important for mobile)
  try {
    await FirebaseFirestore.instance.enableNetwork();
    final firestore = FirebaseFirestore.instance;
    // Enable offline persistence with 100MB cache
    await firestore.disableNetwork();
    await firestore.enableNetwork();
    firestore.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: 104857600, // 100MB cache
    );
  } on Exception catch (e) {
    debugPrint('⚠️ Firestore offline persistence setup: $e');
  }
}
