import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/section_model.dart';
import '../models/video_model.dart';

/// Firestore API Service for course, session, and quiz operations
class FirestoreService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get all courses, optionally filtered by department
  static Future<List<Map<String, dynamic>>> getCourses({
    String? department,
    int limit = 10,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _firestore.collection('courses');

      // Filter by department if provided
      if (department != null && department.isNotEmpty) {
        query = query.where('department', isEqualTo: department);
      }

      // Limit results
      query = query.limit(limit);

      final snapshot = await query.get();
      final courses = snapshot.docs
          .map((doc) => {
                'id': doc.id,
                ...doc.data(),
              })
          .toList();

      // Debug log to check what fields are in Firestore
      debugPrint('\n📊 FIRESTORE DATA DEBUG:');
      for (var i = 0; i < courses.take(3).length; i++) {
        final course = courses[i];
        debugPrint('  Course ${i + 1}: ${course['title']}');
        debugPrint('    Fields: ${course.keys.join(', ')}');
        debugPrint('    youtubeUrl: ${course['youtubeUrl'] ?? 'NOT FOUND'}');
        debugPrint('    videoUrl: ${course['videoUrl'] ?? 'NOT FOUND'}');
        final videoFields = course.entries
            .where((e) => e.key.toLowerCase().contains('video'))
            .map((e) => '${e.key}: ${e.value}')
            .join(', ');
        debugPrint('    All video fields: $videoFields');
      }
      debugPrint('');

      return courses;
    } on Exception catch (e) {
      throw Exception('Error fetching courses: ${e.toString()}');
    }
  }

  /// Get single course by ID
  static Future<Map<String, dynamic>?> getCourseById(String courseId) async {
    try {
      final doc = await _firestore.collection('courses').doc(courseId).get();
      if (doc.exists) {
        return {
          'id': doc.id,
          ...doc.data() ?? {},
        };
      }
      return null;
    } on Exception catch (e) {
      throw Exception('Error fetching course: ${e.toString()}');
    }
  }

  /// Create a new session for user
  static Future<String> createSession({
    required String userId,
    required String courseId,
    required String courseName,
    required String department,
  }) async {
    try {
      final sessionRef = _firestore.collection('sessions').doc();

      await sessionRef.set({
        'userId': userId,
        'courseId': courseId,
        'courseName': courseName,
        'department': department,
        'sessionStartTime': DateTime.now(),
        'videoPlaybackTime': 0,
        'videoTotalTime': 0,
        'completionStatus': 'Started',
        'createdAt': DateTime.now(),
        'updatedAt': DateTime.now(),
      });

      return sessionRef.id;
    } on Exception catch (e) {
      throw Exception('Error creating session: ${e.toString()}');
    }
  }

  /// Update session progress
  static Future<void> updateSessionProgress({
    required String sessionId,
    required int videoPlaybackTime,
    required int videoTotalTime,
    required String completionStatus,
  }) async {
    try {
      await _firestore.collection('sessions').doc(sessionId).update({
        'videoPlaybackTime': videoPlaybackTime,
        'videoTotalTime': videoTotalTime,
        'completionStatus': completionStatus,
        'sessionEndTime': DateTime.now(),
        'updatedAt': DateTime.now(),
      });
    } on Exception catch (e) {
      throw Exception('Error updating session: ${e.toString()}');
    }
  }

  /// Get user sessions
  static Future<List<Map<String, dynamic>>> getUserSessions(
      String userId) async {
    try {
      final snapshot = await _firestore
          .collection('sessions')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => {
                'id': doc.id,
                ...doc.data(),
              })
          .toList();
    } on Exception catch (e) {
      throw Exception('Error fetching sessions: ${e.toString()}');
    }
  }

  /// Get session by ID
  static Future<Map<String, dynamic>?> getSessionById(String sessionId) async {
    try {
      final doc = await _firestore.collection('sessions').doc(sessionId).get();
      if (doc.exists) {
        return {
          'id': doc.id,
          ...doc.data() ?? {},
        };
      }
      return null;
    } on Exception catch (e) {
      throw Exception('Error fetching session: ${e.toString()}');
    }
  }

  /// Initialize quiz session
  static Future<String> initializeQuiz({
    required String userId,
    required String courseId,
    required String courseName,
    required List<Map<String, dynamic>> questions,
  }) async {
    try {
      final quizRef = _firestore.collection('quiz_sessions').doc();

      await quizRef.set({
        'userId': userId,
        'courseId': courseId,
        'courseName': courseName,
        'questions': questions,
        'currentQuestion': 0,
        'answers': [],
        'score': 0,
        'status': 'in_progress',
        'startTime': DateTime.now(),
        'endTime': null,
        'createdAt': DateTime.now(),
        'updatedAt': DateTime.now(),
      });

      return quizRef.id;
    } on Exception catch (e) {
      throw Exception('Error initializing quiz: ${e.toString()}');
    }
  }

  /// Update quiz answer
  static Future<void> updateQuizAnswer({
    required String quizSessionId,
    required int questionIndex,
    required String selectedOption,
  }) async {
    try {
      final quizDoc =
          await _firestore.collection('quiz_sessions').doc(quizSessionId).get();

      if (!quizDoc.exists) {
        throw Exception('Quiz session not found');
      }

      final answers = List<Map<String, dynamic>>.from(
        quizDoc.data()?['answers'] ?? [],
      );

      // Update or add answer
      final answerIndex = answers.indexWhere(
        (ans) => ans['questionIndex'] == questionIndex,
      );

      if (answerIndex >= 0) {
        answers[answerIndex]['selectedOption'] = selectedOption;
      } else {
        answers.add({
          'questionIndex': questionIndex,
          'selectedOption': selectedOption,
        });
      }

      await _firestore.collection('quiz_sessions').doc(quizSessionId).update({
        'answers': answers,
        'updatedAt': DateTime.now(),
      });
    } on Exception catch (e) {
      throw Exception('Error updating quiz answer: ${e.toString()}');
    }
  }

  /// Submit quiz
  static Future<Map<String, dynamic>> submitQuiz({
    required String quizSessionId,
    required List<Map<String, dynamic>> answers,
    required int score,
  }) async {
    try {
      await _firestore.collection('quiz_sessions').doc(quizSessionId).update({
        'answers': answers,
        'score': score,
        'status': 'completed',
        'endTime': DateTime.now(),
        'updatedAt': DateTime.now(),
      });

      return {
        'success': true,
        'message': 'Quiz submitted successfully',
        'score': score,
      };
    } on Exception catch (e) {
      throw Exception('Error submitting quiz: ${e.toString()}');
    }
  }

  /// Get user's quiz sessions
  static Future<List<Map<String, dynamic>>> getUserQuizSessions(
    String userId,
  ) async {
    try {
      final snapshot = await _firestore
          .collection('quiz_sessions')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => {
                'id': doc.id,
                ...doc.data(),
              })
          .toList();
    } on Exception catch (e) {
      throw Exception('Error fetching quiz sessions: ${e.toString()}');
    }
  }

  /// Log user progress/analytics
  static Future<void> logProgress({
    required String userId,
    required String courseId,
    required String action,
    required Map<String, dynamic> metadata,
  }) async {
    try {
      await _firestore.collection('progress_logs').add({
        'userId': userId,
        'courseId': courseId,
        'action': action,
        'metadata': metadata,
        'timestamp': DateTime.now(),
      });
    } on Exception catch (e) {
      throw Exception('Error logging progress: ${e.toString()}');
    }
  }

  /// Get user progress for a course
  static Future<Map<String, dynamic>?> getUserCourseProgress({
    required String userId,
    required String courseId,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('user_progress')
          .where('userId', isEqualTo: userId)
          .where('courseId', isEqualTo: courseId)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        return {
          'id': doc.id,
          ...doc.data(),
        };
      }
      return null;
    } on Exception catch (e) {
      throw Exception('Error fetching progress: ${e.toString()}');
    }
  }

  /// Update user course progress
  static Future<void> updateCourseProgress({
    required String userId,
    required String courseId,
    required String courseName,
    required double progressPercentage,
    required String completionStatus,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('user_progress')
          .where('userId', isEqualTo: userId)
          .where('courseId', isEqualTo: courseId)
          .get();

      if (snapshot.docs.isNotEmpty) {
        // Update existing progress
        await snapshot.docs.first.reference.update({
          'progressPercentage': progressPercentage,
          'completionStatus': completionStatus,
          'lastAccessedAt': DateTime.now(),
        });
      } else {
        // Create new progress entry
        await _firestore.collection('user_progress').add({
          'userId': userId,
          'courseId': courseId,
          'courseName': courseName,
          'progressPercentage': progressPercentage,
          'completionStatus': completionStatus,
          'startedAt': DateTime.now(),
          'lastAccessedAt': DateTime.now(),
          'createdAt': DateTime.now(),
        });
      }
    } on Exception catch (e) {
      throw Exception('Error updating progress: ${e.toString()}');
    }
  }

  /// Get videos by lesson ID
  static Future<List<Video>> getVideosByLesson(String lessonId) async {
    try {
      final snapshot = await _firestore
          .collection('videos')
          .where('lessonId', isEqualTo: lessonId)
          .orderBy('uploadDate', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => Video.fromJson({
                'id': doc.id,
                ...doc.data(),
              }))
          .toList();
    } on Exception catch (e) {
      debugPrint('Error fetching videos for lesson $lessonId: $e');
      return [];
    }
  }

  /// Get all sections for a course, ordered by section order
  static Future<List<Section>> getSectionsByCourse(String courseId) async {
    try {
      final snapshot = await _firestore
          .collection('sections')
          .where('courseId', isEqualTo: courseId)
          .orderBy('sectionOrder', descending: false)
          .get();

      return snapshot.docs
          .map((doc) => Section.fromJson({
                'id': doc.id,
                ...doc.data(),
              }))
          .toList();
    } on Exception catch (e) {
      debugPrint('Error fetching sections for course $courseId: $e');
      return [];
    }
  }

  /// Get all lessons for a section, ordered by lesson order
  static Future<List<Lesson>> getLessonsBySection(String sectionId) async {
    try {
      final snapshot = await _firestore
          .collection('lessons')
          .where('sectionId', isEqualTo: sectionId)
          .orderBy('lessonOrder', descending: false)
          .get();

      return snapshot.docs
          .map((doc) => Lesson.fromJson({
                'id': doc.id,
                ...doc.data(),
              }))
          .toList();
    } on Exception catch (e) {
      debugPrint('Error fetching lessons for section $sectionId: $e');
      return [];
    }
  }

  /// Get all lessons for a course across all sections
  static Future<List<Lesson>> getLessonsByCourse(String courseId) async {
    try {
      final snapshot = await _firestore
          .collection('lessons')
          .where('courseId', isEqualTo: courseId)
          .orderBy('lessonOrder', descending: false)
          .get();

      return snapshot.docs
          .map((doc) => Lesson.fromJson({
                'id': doc.id,
                ...doc.data(),
              }))
          .toList();
    } on Exception catch (e) {
      debugPrint('Error fetching lessons for course $courseId: $e');
      return [];
    }
  }

  /// Get videos from course_sessions collection by course name
  static Future<List<Map<String, dynamic>>> getVideosByCourseName(
    String courseName,
  ) async {
    try {
      final snapshot = await _firestore
          .collection('course_sessions')
          .where('name', isEqualTo: courseName)
          .get();

      if (snapshot.docs.isEmpty) {
        debugPrint('No course session found with name: $courseName');
        return [];
      }

      final doc = snapshot.docs.first;
      final videos = List<Map<String, dynamic>>.from(
        doc.data()['videos'] ?? [],
      );

      debugPrint(
        'Found ${videos.length} videos for course: $courseName',
      );
      return videos;
    } on Exception catch (e) {
      debugPrint('Error fetching videos for course $courseName: $e');
      return [];
    }
  }

  /// Get videos from course_sessions by course name and department
  static Future<List<Map<String, dynamic>>> getVideosByDepartmentAndCourse(
    String department,
    String courseName,
  ) async {
    try {
      debugPrint(
        '🔍 Searching videos for department: $department, course: $courseName',
      );

      // First, try exact match with department and name
      final snapshot = await _firestore
          .collection('course_sessions')
          .where('department', isEqualTo: department)
          .where('name', isEqualTo: courseName)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        final videos =
            List<Map<String, dynamic>>.from(doc.data()['videos'] ?? []);
        debugPrint(
          '✅ Found ${videos.length} videos for $courseName in $department',
        );
        return videos;
      }

      // If not found, try just by course name
      debugPrint('⚠️ No exact match found, trying course name only...');
      final courseNameSnapshot = await _firestore
          .collection('course_sessions')
          .where('name', isEqualTo: courseName)
          .get();

      if (courseNameSnapshot.docs.isNotEmpty) {
        final doc = courseNameSnapshot.docs.first;
        final videos =
            List<Map<String, dynamic>>.from(doc.data()['videos'] ?? []);
        debugPrint('✅ Found ${videos.length} videos by course name only');
        return videos;
      }

      debugPrint('❌ No course session found for: $courseName in $department');

      // Debug: Log all available course sessions
      final allSessions = await _firestore.collection('course_sessions').get();
      debugPrint('Available course sessions:');
      for (final doc in allSessions.docs) {
        debugPrint(
          '  - ${doc.data()['name']} (${doc.data()['department']})',
        );
      }

      return [];
    } on Exception catch (e) {
      debugPrint('Error fetching videos: $e');
      return [];
    }
  }

  /// Create a new section in a course
  static Future<String> createSection({
    required String courseId,
    required String title,
    required String description,
    required int sectionOrder,
  }) async {
    try {
      final sectionRef = _firestore.collection('sections').doc();

      await sectionRef.set({
        'courseId': courseId,
        'title': title,
        'description': description,
        'sectionOrder': sectionOrder,
        'createdAt': DateTime.now(),
      });

      return sectionRef.id;
    } on Exception catch (e) {
      throw Exception('Error creating section: ${e.toString()}');
    }
  }

  /// Update section details
  static Future<void> updateSection({
    required String sectionId,
    required String title,
    required String description,
    required int sectionOrder,
  }) async {
    try {
      await _firestore.collection('sections').doc(sectionId).update({
        'title': title,
        'description': description,
        'sectionOrder': sectionOrder,
      });
    } on Exception catch (e) {
      throw Exception('Error updating section: ${e.toString()}');
    }
  }

  /// Upload a new lesson (video) to a section
  static Future<String> uploadLesson({
    required String sectionId,
    required String courseId,
    required String title,
    required String description,
    required String videoUrl,
    required int duration,
    required int lessonOrder,
    required String uploadedBy,
    String thumbnailUrl = '',
  }) async {
    try {
      final lessonRef = _firestore.collection('lessons').doc();

      await lessonRef.set({
        'sectionId': sectionId,
        'courseId': courseId,
        'title': title,
        'description': description,
        'videoUrl': videoUrl,
        'duration': duration,
        'lessonOrder': lessonOrder,
        'thumbnailUrl': thumbnailUrl,
        'uploadedAt': DateTime.now(),
        'uploadedBy': uploadedBy,
      });

      return lessonRef.id;
    } on Exception catch (e) {
      throw Exception('Error uploading lesson: ${e.toString()}');
    }
  }

  /// Update lesson order within a section
  static Future<void> updateLessonOrder({
    required String lessonId,
    required int newOrder,
  }) async {
    try {
      await _firestore.collection('lessons').doc(lessonId).update({
        'lessonOrder': newOrder,
      });
    } on Exception catch (e) {
      throw Exception('Error updating lesson order: ${e.toString()}');
    }
  }

  /// Delete a lesson
  static Future<void> deleteLesson(String lessonId) async {
    try {
      await _firestore.collection('lessons').doc(lessonId).delete();
    } on Exception catch (e) {
      throw Exception('Error deleting lesson: ${e.toString()}');
    }
  }

  /// Delete a section and its lessons
  static Future<void> deleteSection(String sectionId) async {
    try {
      // Delete all lessons in this section
      final lessonSnapshot = await _firestore
          .collection('lessons')
          .where('sectionId', isEqualTo: sectionId)
          .get();

      for (final doc in lessonSnapshot.docs) {
        await doc.reference.delete();
      }

      // Delete the section
      await _firestore.collection('sections').doc(sectionId).delete();
    } on Exception catch (e) {
      throw Exception('Error deleting section: ${e.toString()}');
    }
  }

  /// Update all course sections order
  static Future<void> updateSectionsOrder(
    List<Map<String, dynamic>> sectionOrders,
  ) async {
    try {
      final batch = _firestore.batch();

      for (final item in sectionOrders) {
        final sectionRef =
            _firestore.collection('sections').doc(item['sectionId']);
        batch.update(sectionRef, {'sectionOrder': item['order']});
      }

      await batch.commit();
    } on Exception catch (e) {
      throw Exception('Error updating sections order: ${e.toString()}');
    }
  }

  /// Update all lessons order in a section
  static Future<void> updateLessonsOrder(
    List<Map<String, dynamic>> lessonOrders,
  ) async {
    try {
      final batch = _firestore.batch();

      for (final item in lessonOrders) {
        final lessonRef =
            _firestore.collection('lessons').doc(item['lessonId']);
        batch.update(lessonRef, {'lessonOrder': item['order']});
      }

      await batch.commit();
    } on Exception catch (e) {
      throw Exception('Error updating lessons order: ${e.toString()}');
    }
  }

  /// Update all courses with real, working YouTube video IDs
  static Future<void> updateCoursesWithRealVideos() async {
    try {
      debugPrint('\n🎬 Starting real video URL update for all courses...');

      // Real, working YouTube video IDs
      const videoIds = {
        'flutter': 'dQw4w9WgXcQ', // Rick Roll - guaranteed
        'python': '8KrtcqB9nOg', // Real Python/IT tutorial
        'web': 'LbU5CIWHP5c', // Web development
        'data': '9bNi6ADzQEI', // Data structures
        'algorithm': 'jVzFosUj8Js', // Algorithms
        'javascript': 'W6NZfCO5SIk', // JavaScript basics
        'react': 'w7ejDZ8SWv8', // React tutorial
        'default': 'dQw4w9WgXcQ', // Default fallback
      };

      // Fetch all courses
      final snapshot = await _firestore.collection('courses').get();
      debugPrint('📊 Found ${snapshot.docs.length} courses');

      var updated = 0;

      for (final doc in snapshot.docs) {
        try {
          final courseData = doc.data();
          final title = (courseData['title'] ?? '').toString().toLowerCase();

          // Determine which video ID to use
          String? videoId;

          if (title.contains('flutter')) {
            videoId = videoIds['flutter'];
          } else if (title.contains('python')) {
            videoId = videoIds['python'];
          } else if (title.contains('web')) {
            videoId = videoIds['web'];
          } else if (title.contains('data')) {
            videoId = videoIds['data'];
          } else if (title.contains('algorithm')) {
            videoId = videoIds['algorithm'];
          } else if (title.contains('javascript')) {
            videoId = videoIds['javascript'];
          } else if (title.contains('react')) {
            videoId = videoIds['react'];
          } else {
            videoId = videoIds['default'];
          }

          if (videoId != null) {
            final newUrl = 'https://youtu.be/$videoId';
            await doc.reference.update({
              'youtubeUrl': newUrl,
              'updatedAt': FieldValue.serverTimestamp(),
            });

            debugPrint('   ✅ Updated "$title" -> youtu.be/$videoId');
            updated++;
          }
        } on Exception catch (e) {
          debugPrint('   ❌ Error updating course: $e');
        }
      }

      debugPrint(
        '✅ Real video update complete! Updated $updated courses\n',
      );
    } on Exception catch (e) {
      debugPrint(
        '❌ Error updating courses with real videos: $e',
      );
    }
  }

  /// Add a video to a specific course session
  /// (department + course name combination)
  static Future<bool> addVideoToCourseSession({
    required String department,
    required String courseName,
    required String videoUrl,
    required String videoTitle,
    String? description,
    String? instructor,
    int? durationMinutes,
  }) async {
    try {
      debugPrint('\n📹 Adding video to course session...');
      debugPrint('   Department: $department');
      debugPrint('   Course: $courseName');
      debugPrint('   Video URL: $videoUrl');

      // Find the course session document
      final snapshot = await _firestore
          .collection('course_sessions')
          .where('department', isEqualTo: department)
          .where('name', isEqualTo: courseName)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        debugPrint('❌ Course session not found for: $department');
        debugPrint('   Course: $courseName');
        return false;
      }

      final docRef = snapshot.docs.first.reference;
      final currentData = snapshot.docs.first.data();

      // Get existing videos or create empty list
      final existingVideos = List<Map<String, dynamic>>.from(
        currentData['videos'] ?? [],
      );

      // Create new video object
      final newVideo = {
        'videoUrl': videoUrl,
        'title': videoTitle,
        'description': description ?? 'No description provided',
        'instructor': instructor ?? 'Unknown Instructor',
        'durationMinutes': durationMinutes ?? 0,
        'viewCount': 0,
        'uploadDate': DateTime.now().toIso8601String(),
        'addedAt': DateTime.now().toIso8601String(),
      };

      // Add to videos list
      existingVideos.add(newVideo);

      // Update document
      await docRef.update({
        'videos': existingVideos,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      debugPrint('✅ Video successfully added to $courseName!');
      debugPrint('   Total videos now: ${existingVideos.length}');
      return true;
    } on Exception catch (e) {
      debugPrint('❌ Error adding video to course session: $e');
      return false;
    }
  }
}
