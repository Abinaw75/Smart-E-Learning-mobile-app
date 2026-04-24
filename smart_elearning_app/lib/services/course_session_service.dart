import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class CourseSessionService {
  static const String collectionName = 'course_sessions';
  static const String baseUrl =
      'https://smart-elearning-5d7e7.firebaseapp.com/api/course-sessions';

  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Create a new course session with videos
  static Future<Map<String, dynamic>> createSession({
    required String name,
    required String description,
    required String department,
    required int numberOfVideos,
    required List<Map<String, dynamic>> videos,
  }) async {
    try {
      // Create session document in Firestore
      final sessionRef = await _firestore.collection(collectionName).add({
        'name': name,
        'description': description,
        'department': department,
        'numberOfVideos': numberOfVideos,
        'videoCount': videos.length,
        'videos': videos.map((video) => {
          'title': video['title'] ?? '',
          'videoUrl': video['url'] ?? '',
          'duration': video['duration'] ?? 0,
          'platform': video['platform'] ?? 'YouTube',
          'uploadedAt': FieldValue.serverTimestamp(),
        }).toList(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'viewCount': 0,
      });

      debugPrint('✅ Session created: ${sessionRef.id}');

      return {
        'success': true,
        'sessionId': sessionRef.id,
        'message': 'Session created successfully',
      };
    } on Exception catch (e) {
      debugPrint('❌ Error creating session: $e');
      return {
        'success': false,
        'message': 'Failed to create session: $e',
      };
    }
  }

  /// Get all course sessions with pagination
  static Future<List<Map<String, dynamic>>> getAllSessions({
    String? department,
    int limit = 50,
  }) async {
    try {
      Query query = _firestore.collection(collectionName);

      // Only add where clause if department filter is needed
      if (department != null && department.isNotEmpty) {
        query = query.where('department', isEqualTo: department);
      } else {
        // Only use orderBy when not filtering by department (to avoid composite index)
        query = query.orderBy('createdAt', descending: true);
      }

      final snapshot = await query.limit(limit).get();

      final sessions = snapshot.docs
          .map((doc) => {
                'id': doc.id,
                ...doc.data()! as Map<String, dynamic>,
              })
          .toList();

      debugPrint('✅ Fetched ${sessions.length} sessions');

      return sessions;
    } on Exception catch (e) {
      debugPrint('❌ Error fetching sessions: $e');
      return [];
    }
  }

  /// Get session by ID
  static Future<Map<String, dynamic>?> getSessionById(String sessionId) async {
    try {
      final doc = await _firestore.collection(collectionName).doc(sessionId).get();

      if (!doc.exists) {
        debugPrint('❌ Session not found: $sessionId');
        return null;
      }

      debugPrint('✅ Fetched session: $sessionId');

      return {
        'id': doc.id,
        ...doc.data()!,
      };
    } on Exception catch (e) {
      debugPrint('❌ Error fetching session: $e');
      return null;
    }
  }

  /// Update course session
  static Future<Map<String, dynamic>> updateSession({
    required String sessionId,
    String? name,
    String? description,
    String? department,
    List<Map<String, dynamic>>? videos,
  }) async {
    try {
      final updateData = <String, dynamic>{};

      if (name != null) {
        updateData['name'] = name;
      }
      if (description != null) {
        updateData['description'] = description;
      }
      if (department != null) {
        updateData['department'] = department;
      }
      if (videos != null && videos.isNotEmpty) {
        updateData['videos'] = videos.map((video) => {
          'title': video['title'] ?? '',
          'videoUrl': video['url'] ?? '',
          'duration': video['duration'] ?? 0,
          'platform': video['platform'] ?? 'YouTube',
        }).toList();
        updateData['numberOfVideos'] = videos.length;
        updateData['videoCount'] = videos.length;
      }

      updateData['updatedAt'] = FieldValue.serverTimestamp();

      if (updateData.isEmpty) {
        return {
          'success': false,
          'message': 'No fields to update',
        };
      }

      await _firestore.collection(collectionName).doc(sessionId).update(updateData);

      debugPrint('✅ Session updated: $sessionId');

      return {
        'success': true,
        'message': 'Session updated successfully',
      };
    } on Exception catch (e) {
      debugPrint('❌ Error updating session: $e');
      return {
        'success': false,
        'message': 'Failed to update session: $e',
      };
    }
  }

  /// Delete course session
  static Future<Map<String, dynamic>> deleteSession(String sessionId) async {
    try {
      await _firestore.collection(collectionName).doc(sessionId).delete();

      debugPrint('✅ Session deleted: $sessionId');

      return {
        'success': true,
        'message': 'Session deleted successfully',
      };
    } on Exception catch (e) {
      debugPrint('❌ Error deleting session: $e');
      return {
        'success': false,
        'message': 'Failed to delete session: $e',
      };
    }
  }

  /// Get sessions by department
  static Future<List<Map<String, dynamic>>> getSessionsByDepartment(
    String department,
  ) async => getAllSessions(department: department);

  /// Count sessions
  static Future<int> getSessionCount({String? department}) async {
    try {
      Query query = _firestore.collection(collectionName);

      if (department != null && department.isNotEmpty) {
        query = query.where('department', isEqualTo: department);
      }

      final snapshot = await query.count().get();
      return snapshot.count ?? 0;
    } on Exception catch (e) {
      debugPrint('❌ Error counting sessions: $e');
      return 0;
    }
  }
}
