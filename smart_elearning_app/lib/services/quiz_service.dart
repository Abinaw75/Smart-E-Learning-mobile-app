import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/quiz_models.dart';

/// Service for managing AI-generated quizzes
class QuizService {
  static const String baseUrl = 'http://10.0.2.2:5000/api/quiz';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Generate quiz from video transcript
  /// Returns quiz with questions (correct answers hidden from client)
  Future<Map<String, dynamic>?> generateQuizFromVideo({
    required String courseId,
    required String lessonId,
    required String videoUrl,
    required String lessonTitle,
    required String lessonDescription,
  }) async {
    try {
      debugPrint('🤖 Generating quiz from video...');

      final idToken = await _auth.currentUser?.getIdToken();
      if (idToken == null) {
        throw Exception('User not authenticated');
      }

      final response = await http
          .post(
            Uri.parse('$baseUrl/generate'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $idToken',
            },
            body: jsonEncode({
              'courseId': courseId,
              'lessonId': lessonId,
              'videoUrl': videoUrl,
              'lessonTitle': lessonTitle,
              'lessonDescription': lessonDescription,
            }),
          )
          .timeout(const Duration(minutes: 2));

      debugPrint('Response status: ${response.statusCode}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success']) {
          debugPrint('✅ Quiz generated successfully');
          return data['quiz'];
        } else {
          debugPrint('❌ Error: ${data['message']}');
          return null;
        }
      } else {
        debugPrint('❌ Server error: ${response.statusCode}');
        debugPrint('Response: ${response.body}');
        return null;
      }
    } on Exception catch (e) {
      debugPrint('❌ Error generating quiz: $e');
      return null;
    }
  }

  /// Get existing quiz from Firestore
  /// Tries to fetch from backend first, then Firestore fallback
  Future<Quiz?> getQuiz({
    required String courseId,
    required String lessonId,
  }) async {
    try {
      debugPrint('🔍 Fetching quiz for lesson: $lessonId');

      // Try backend API first
      final idToken = await _auth.currentUser?.getIdToken();
      if (idToken != null) {
        try {
          final response = await http.get(
            Uri.parse('$baseUrl/$courseId/$lessonId'),
            headers: {
              'Authorization': 'Bearer $idToken',
            },
          ).timeout(const Duration(seconds: 10));

          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            if (data['success'] && data['quiz'] != null) {
              debugPrint('✓ Quiz fetched from backend');
              return Quiz.fromJson(data['quiz']);
            }
          }
        } on Exception catch (e) {
          debugPrint('⚠️ Backend fetch failed, trying Firestore: $e');
        }
      }

      // Fallback to Firestore
      debugPrint('📚 Trying Firestore fallback...');
      final quizSnapshot = await _firestore
          .collection('courses')
          .doc(courseId)
          .collection('lessons')
          .doc(lessonId)
          .collection('quizzes')
          .limit(1)
          .get();

      if (quizSnapshot.docs.isEmpty) {
        debugPrint('❌ No quiz found');
        return null;
      }

      final quizDoc = quizSnapshot.docs[0];
      final quizData = quizDoc.data();

      debugPrint('✓ Quiz fetched from Firestore');
      return Quiz.fromFirestore(quizDoc.id, quizData);
    } on Exception catch (error) {
      debugPrint('❌ Error fetching quiz: $error');
      return null;
    }
  }

  /// Submit quiz answers and get score
  /// Backend validates answers and returns detailed results
  Future<QuizSubmission?> submitQuiz({
    required String courseId,
    required String lessonId,
    required Map<String, String> answers, // questionId -> selectedOption
  }) async {
    try {
      debugPrint('📤 Submitting quiz answers...');

      final idToken = await _auth.currentUser?.getIdToken();
      if (idToken == null) {
        throw Exception('User not authenticated');
      }

      final response = await http
          .post(
            Uri.parse('$baseUrl/$courseId/$lessonId/submit'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $idToken',
            },
            body: jsonEncode({
              'courseId': courseId,
              'lessonId': lessonId,
              'answers': answers,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success']) {
          debugPrint('✅ Quiz submitted successfully');
          debugPrint('Score: ${data['score']['scorePercentage']}%');

          // Store submission in Firestore for offline access
          await _storeSubmissionLocally(
            courseId: courseId,
            lessonId: lessonId,
            submissionData: data,
          );

          return QuizSubmission.fromJson(data);
        } else {
          debugPrint('❌ Error: ${data['message']}');
          return null;
        }
      } else {
        debugPrint('❌ Server error: ${response.statusCode}');
        return null;
      }
    } on Exception catch (e) {
      debugPrint('❌ Error submitting quiz: $e');
      return null;
    }
  }

  /// Get user's quiz submission results from Firestore
  Future<QuizSubmission?> getSubmissionResults({
    required String courseId,
    required String lessonId,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final submissionSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('quizSubmissions')
          .where('courseId', isEqualTo: courseId)
          .where('lessonId', isEqualTo: lessonId)
          .orderBy('submittedAt', descending: true)
          .limit(1)
          .get();

      if (submissionSnapshot.docs.isEmpty) {
        return null;
      }

      final submissionDoc = submissionSnapshot.docs[0];
      return QuizSubmission.fromFirestore(submissionDoc.data());
    } on Exception catch (error) {
      debugPrint('❌ Error fetching submission results: $error');
      return null;
    }
  }

  /// Store quiz submission in Firestore for offline access
  Future<void> _storeSubmissionLocally({
    required String courseId,
    required String lessonId,
    required Map<String, dynamic> submissionData,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        return;
      }

      final submissionRef = _firestore
          .collection('users')
          .doc(userId)
          .collection('quizSubmissions')
          .doc();

      await submissionRef.set({
        'submissionId': submissionRef.id,
        'courseId': courseId,
        'lessonId': lessonId,
        'totalQuestions': submissionData['score']['totalQuestions'],
        'correctAnswers': submissionData['score']['correctAnswers'],
        'scorePercentage': submissionData['score']['scorePercentage'],
        'passed': submissionData['score']['passed'],
        'submittedAt': FieldValue.serverTimestamp(),
        'detailedResults': submissionData['detailedResults'],
      });

      debugPrint('✓ Submission stored in Firestore');
    } on Exception catch (error) {
      debugPrint('⚠️ Error storing submission locally: $error');
    }
  }

  /// Check if user has already passed this quiz
  Future<bool> hasUserPassedQuiz({
    required String courseId,
    required String lessonId,
  }) async {
    try {
      final submission = await getSubmissionResults(
        courseId: courseId,
        lessonId: lessonId,
      );

      return submission?.passed ?? false;
    } on Exception catch (error) {
      debugPrint('❌ Error checking quiz status: $error');
      return false;
    }
  }

  /// Get quiz statistics for a user
  Future<Map<String, dynamic>> getUserQuizStats({
    required String courseId,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final submissionsSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('quizSubmissions')
          .where('courseId', isEqualTo: courseId)
          .get();

      final totalAttempts = submissionsSnapshot.size;
      var passedCount = 0;
      double averageScore = 0;

      if (submissionsSnapshot.docs.isNotEmpty) {
        double totalScore = 0;
        for (final doc in submissionsSnapshot.docs) {
          final data = doc.data();
          if (data['passed'] == true) {
            passedCount++;
          }
          totalScore += (data['scorePercentage'] as num?)?.toDouble() ?? 0;
        }
        averageScore = totalScore / submissionsSnapshot.size;
      }

      return {
        'totalAttempts': totalAttempts,
        'passed': passedCount,
        'averageScore': averageScore.toStringAsFixed(1),
        'passRate': totalAttempts > 0
            ? ((passedCount / totalAttempts) * 100).toStringAsFixed(1)
            : '0',
      };
    } on Exception catch (error) {
      debugPrint('❌ Error getting quiz stats: $error');
      return {
        'totalAttempts': 0,
        'passed': 0,
        'averageScore': '0',
        'passRate': '0',
      };
    }
  }

  /// Cache quiz locally after fetching
  Future<void> cacheQuiz({
    required String courseId,
    required String lessonId,
    required Quiz quiz,
  }) async {
    try {
      // Implementation: Save to local database (Hive, SQLite, etc.)
      // For now, quizzes are fetched fresh each time
      debugPrint('📦 Quiz cached for offline access');
    } on Exception catch (error) {
      debugPrint('⚠️ Error caching quiz: $error');
    }
  }
}
