import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Service to manage video watch progress and resume timestamps
/// Stores user's viewing progress in Firestore for resume functionality
class VideoProgressService {
  factory VideoProgressService() => _instance;

  VideoProgressService._internal();
  static final VideoProgressService _instance =
      VideoProgressService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get user's watch progress for a specific video
  /// Returns Duration of last watched position, or null if not watched
  Future<Duration?> getWatchProgress({
    required String courseId,
    required String videoUrl,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        return null;
      }

      final docSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('watchProgress')
          .doc(courseId)
          .get();

      if (docSnapshot.exists) {
        final data = docSnapshot.data();
        final seconds = data?['lastWatchPosition'] as int?;
        return seconds != null ? Duration(seconds: seconds) : null;
      }
      return null;
    } on FirebaseException catch (e, stackTrace) {
      debugPrint(
          'Firebase error getting watch progress: $e\nStack: $stackTrace');
      return null;
    } on Exception catch (e, stackTrace) {
      debugPrint('Error getting watch progress: $e\nStack: $stackTrace');
      return null;
    }
  }

  /// Save video watch progress
  /// Called periodically while video is playing
  Future<void> saveWatchProgress({
    required String courseId,
    required String videoUrl,
    required Duration currentPosition,
    required Duration totalDuration,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        return;
      }

      final progressPercentage = totalDuration.inSeconds > 0
          ? (currentPosition.inSeconds / totalDuration.inSeconds) * 100
          : 0.0;

      await _firestore
          .collection('users')
          .doc(userId)
          .collection('watchProgress')
          .doc(courseId)
          .set({
        'courseId': courseId,
        'videoUrl': videoUrl,
        'lastWatchPosition': currentPosition.inSeconds,
        'totalDuration': totalDuration.inSeconds,
        'progressPercentage': progressPercentage,
        'lastWatchedAt': FieldValue.serverTimestamp(),
        'isCompleted':
            progressPercentage >= 95, // Mark as completed if 95% watched
      }, SetOptions(merge: true));

      debugPrint(
        '✅ Video progress saved to Firestore: '
        '$progressPercentage% (${currentPosition.inSeconds}s/${totalDuration.inSeconds}s)',
      );
    } on FirebaseException catch (e, stackTrace) {
      debugPrint(
          'Firebase error saving watch progress: $e\nStack: $stackTrace');
    } on Exception catch (e, stackTrace) {
      debugPrint('Error saving watch progress: $e\nStack: $stackTrace');
    }
  }

  /// Check if video is already completed
  Future<bool> isVideoCompleted({required String courseId}) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        return false;
      }

      final docSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('watchProgress')
          .doc(courseId)
          .get();

      if (docSnapshot.exists) {
        return docSnapshot.data()?['isCompleted'] as bool? ?? false;
      }
      return false;
    } on FirebaseException catch (e, stackTrace) {
      debugPrint(
          'Firebase error checking video completion: $e\nStack: $stackTrace');
      return false;
    } on Exception catch (e, stackTrace) {
      debugPrint('Error checking video completion: $e\nStack: $stackTrace');
      return false;
    }
  }

  /// Get progress percentage for a video
  Future<double> getProgressPercentage({required String courseId}) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        return 0.0;
      }

      final docSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('watchProgress')
          .doc(courseId)
          .get();

      if (docSnapshot.exists) {
        return (docSnapshot.data()?['progressPercentage'] as num?)
                ?.toDouble() ??
            0.0;
      }
      return 0.0;
    } on FirebaseException catch (e, stackTrace) {
      debugPrint(
          'Firebase error getting progress percentage: $e\nStack: $stackTrace');
      return 0.0;
    } on Exception catch (e, stackTrace) {
      debugPrint('Error getting progress percentage: $e\nStack: $stackTrace');
      return 0.0;
    }
  }
}
