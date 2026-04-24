import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Debug helper to manually populate Firestore with test video URLs
class FirestoreDebugHelper {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Test video URLs that definitely work
  static const Map<String, String> testVideos = {
    'flutter': 'https://youtu.be/dQw4w9WgXcQ', // Rick Roll (always works)
    'python': 'https://youtu.be/8KrtcqB9nOg', // Python tutorial
    'web': 'https://youtu.be/LbU5CIWHP5c', // Web dev
    'data': 'https://youtu.be/9bNi6ADzQEI', // Data structures
    'algorithm': 'https://youtu.be/jVzFosUj8Js', // Algorithms
    'javascript': 'https://youtu.be/W6NZfCO5SIk', // JavaScript
    'react': 'https://youtu.be/w7ejDZ8SWv8', // React
    'default': 'https://youtu.be/dQw4w9WgXcQ',
  };

  /// Update a single course with a test video URL
  static Future<void> updateCourseVideo({
    required String courseId,
    required String videoUrl,
  }) async {
    try {
      debugPrint('\n🎥 Updating course $courseId with video: $videoUrl');

      await _firestore.collection('courses').doc(courseId).update({
        'youtubeUrl': videoUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      debugPrint('✅ Course $courseId updated successfully!');
    } on Exception catch (e) {
      debugPrint('❌ Error updating course: $e');
      rethrow;
    }
  }

  /// Update first course from each category with test videos
  static Future<Map<String, dynamic>> populateTestVideos() async {
    final results = {
      'updated': 0,
      'failed': 0,
      'courses': <String>[],
    };

    try {
      debugPrint('\n🎬 Starting Firestore test video population...');

      // Get all courses
      final snapshot = await _firestore.collection('courses').get();
      debugPrint('📊 Found ${snapshot.docs.length} courses');

      // Track which categories we've updated
      final updatedCategories = <String>{};

      for (final doc in snapshot.docs) {
        final courseData = doc.data();
        final title = (courseData['title'] ?? '').toString().toLowerCase();
        final currentUrl = courseData['youtubeUrl'] ?? '';

        // Skip if already has a video URL
        if (currentUrl.isNotEmpty && currentUrl.startsWith('http')) {
          debugPrint(
            '⏭️  Course "${courseData['title']}" already has video URL',
          );
          continue;
        }

        // Find matching video
        String? videoUrl;
        String? category;

        if (title.contains('flutter')) {
          videoUrl = testVideos['flutter'];
          category = 'flutter';
        } else if (title.contains('python')) {
          videoUrl = testVideos['python'];
          category = 'python';
        } else if (title.contains('web')) {
          videoUrl = testVideos['web'];
          category = 'web';
        } else if (title.contains('data')) {
          videoUrl = testVideos['data'];
          category = 'data';
        } else if (title.contains('algorithm') || title.contains('algo')) {
          videoUrl = testVideos['algorithm'];
          category = 'algorithm';
        } else if (title.contains('javascript') || title.contains('js')) {
          videoUrl = testVideos['javascript'];
          category = 'javascript';
        } else if (title.contains('react')) {
          videoUrl = testVideos['react'];
          category = 'react';
        }

        if (videoUrl != null && category != null) {
          // Only update one per category
          if (!updatedCategories.contains(category)) {
            try {
              await doc.reference.update({
                'youtubeUrl': videoUrl,
                'updatedAt': FieldValue.serverTimestamp(),
              });

              (results['courses']! as List<dynamic>).add(
                '${courseData['title']} → $category',
              );
              updatedCategories.add(category);
              final currentUpdated = (results['updated'] as int?) ?? 0;
              results['updated'] = currentUpdated + 1;

              debugPrint(
                '✅ Updated: "${courseData['title']}" → $videoUrl',
              );
            } on Exception catch (e) {
              final currentFailed = (results['failed'] as int?) ?? 0;
              results['failed'] = currentFailed + 1;
              debugPrint('❌ Error updating ${courseData['title']}: $e');
            }
          }
        }
      }

      debugPrint(
        '\n✅ Test video population complete!\n'
        '   Updated: ${results['updated']}\n'
        '   Failed: ${results['failed']}'
        '',
      );
    } on Exception catch (e) {
      debugPrint('❌ Error during population: $e');
      rethrow;
    }

    return results;
  }

  /// Clear all video URLs (for testing)
  static Future<void> clearAllVideoUrls() async {
    try {
      debugPrint('\n🗑️  Clearing all video URLs...');

      final snapshot = await _firestore.collection('courses').get();

      for (final doc in snapshot.docs) {
        await doc.reference.update({'youtubeUrl': ''});
      }

      debugPrint('✅ Cleared all video URLs');
    } on Exception catch (e) {
      debugPrint('❌ Error clearing URLs: $e');
      rethrow;
    }
  }

  /// Get Firebase collection structure and sample data
  static Future<Map<String, dynamic>> getFirebaseInfo() async {
    try {
      debugPrint('\n📊 Fetching Firebase collection info...');

      final snapshot = await _firestore.collection('courses').limit(3).get();

      final courseCount =
          (await _firestore.collection('courses').count().get()).count;

      final info = {
        'total_courses': courseCount,
        'sample_fields': <String>[],
        'video_field_exists': false,
        'sample_courses': <Map<String, dynamic>>[],
      };

      for (final doc in snapshot.docs) {
        final data = doc.data();
        (info['sample_fields']! as List<dynamic>).addAll(
          data.keys.where((k) => !k.startsWith('_')),
        );

        if (data.containsKey('youtubeUrl') &&
            (data['youtubeUrl'] as String).isNotEmpty) {
          info['video_field_exists'] = true;
        }

        (info['sample_courses']! as List<dynamic>).add({
          'title': data['title'],
          'youtubeUrl': data['youtubeUrl'] ?? 'NOT SET',
          'updatedAt': data['updatedAt'],
        });
      }

      return info;
    } on Exception catch (e) {
      debugPrint('❌ Error fetching Firebase info: $e');
      rethrow;
    }
  }

  /// Create a test course with a known working video if it doesn't exist
  /// NOTE: This method is deprecated and should not be used in production
  @deprecated
  static Future<String?> ensureTestCourseExists() async {
    throw UnimplementedError(
      'Test course creation has been disabled. Use only real production courses.',
    );
  }
}
