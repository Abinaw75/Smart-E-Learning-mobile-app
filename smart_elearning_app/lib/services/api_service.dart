import 'dart:convert';

import 'package:http/http.dart' as http;
// import '../models/user_model.dart'; // Currently unused
import 'firestore_service.dart';

class ApiService {
  static const String baseUrl =
      'http://10.0.2.2:5000/api'; // For Android Emulator
  // For physical device/web: 'http://YOUR_BACKEND_IP:5000/api'

  static String? token;

  static Map<String, String> _headers() => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  // Quiz APIs
  static Future<Map<String, dynamic>> getQuiz(String courseId) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/quiz/quiz/$courseId'),
            headers: _headers(),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () =>
                throw Exception('Request timeout after 30 seconds'),
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'quiz': data['quiz'],
          'userProgress': data['userProgress'],
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to fetch quiz',
          'statusCode': response.statusCode,
        };
      }
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> updateVideoProgress({
    required String courseId,
    required int watchDuration,
    required int totalDuration,
    required bool skipped,
  }) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/quiz/video-progress/$courseId'),
            headers: _headers(),
            body: jsonEncode({
              'watchDuration': watchDuration,
              'totalDuration': totalDuration,
              'skipped': skipped,
            }),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () =>
                throw Exception('Request timeout after 30 seconds'),
          );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': jsonDecode(response.body),
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to update video progress',
        };
      }
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> submitQuiz({
    required String courseId,
    required List<Map<String, dynamic>> answers,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/quiz/submit-quiz/$courseId'),
            headers: _headers(),
            body: jsonEncode({
              'answers': answers,
            }),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () =>
                throw Exception('Request timeout after 30 seconds'),
          );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': jsonDecode(response.body),
        };
      } else if (response.statusCode == 403) {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Video not watched fully',
          'watchPercentage': data['watchPercentage'],
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to submit quiz',
        };
      }
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> getQuizResults(String courseId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/quiz/results/$courseId'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': jsonDecode(response.body),
        };
      } else {
        return {
          'success': false,
          'message': 'No quiz results found',
        };
      }
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  // Courses APIs - Using Dummy Data Only (MongoDB Disconnected)
  static Future<Map<String, dynamic>> getCourses({
    String? department,
    String? status,
  }) async {
    try {
      // Import and use FirestoreService to fetch courses from Firebase
      final courses = await FirestoreService.getCourses(
        department: department,
        limit: 50,
      );
      return {
        'success': true,
        'courses': courses,
      };
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Error loading courses: ${e.toString()}',
        'courses': [],
      };
    }
  }

  // User Progress APIs
  static Future<Map<String, dynamic>> getUserProgress() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/progress/user-progress'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'progress': data['progress'] ?? [],
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to fetch user progress',
        };
      }
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> getCompletedVideos() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/progress/completed-videos'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'completedVideos': data['completedVideos'] ?? [],
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to fetch completed videos',
        };
      }
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  // Resources APIs
  static Future<Map<String, dynamic>> getResources({
    String? department,
  }) async {
    try {
      var url = '$baseUrl/courses/resources';
      if (department != null) {
        url += '?department=$department';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'resources': data['resources'] ?? [],
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to fetch resources',
        };
      }
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  // Session APIs
  static Future<Map<String, dynamic>> startSession({
    required String courseId,
    required String department,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/sessions/start-session'),
        headers: _headers(),
        body: jsonEncode({
          'courseId': courseId,
          'department': department,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'session': data['session'],
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to start session',
        };
      }
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> updateSession({
    required String sessionId,
    required int videoPlaybackTime,
    required int videoTotalTime,
    String? action,
    bool? contentViewed,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/sessions/update-session/$sessionId'),
        headers: _headers(),
        body: jsonEncode({
          'videoPlaybackTime': videoPlaybackTime,
          'videoTotalTime': videoTotalTime,
          'action': action,
          'contentViewed': contentViewed ?? true,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'session': data['session'],
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to update session',
        };
      }
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> endSession(String sessionId) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/sessions/end-session/$sessionId'),
        headers: _headers(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'sessionSummary': data['sessionSummary'],
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to end session',
        };
      }
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }
}
