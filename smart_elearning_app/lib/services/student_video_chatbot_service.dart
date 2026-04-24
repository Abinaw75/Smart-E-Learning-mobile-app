import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class StudentVideoChatabotService {
  // ✅ Groq API — Free, fast, no quota issues
  static const String _groqUrl =
      'https://api.groq.com/openai/v1/chat/completions';
  static String _apiKey = '';

  static set apiKey(String key) {
    _apiKey = key;
  }

  static Future<String> getAIResponse({
    required String courseId,
    required String videoTitle,
    required String videoDescription,
    required String studentQuestion,
    required List<Map<String, String>> chatHistory,
  }) async {
    if (_apiKey.isEmpty) {
      return 'API key not configured. Please check settings.';
    }

    // On web, use simple responses due to CORS restrictions
    if (kIsWeb) {
      return _generateWebFallbackResponse(videoTitle, studentQuestion);
    }

    try {
      // ✅ Build messages
      final messages = <Map<String, String>>[
        {
          'role': 'system',
          'content': '''
You are a helpful AI tutor assistant for an e-learning app.
The student is watching a video titled: "$videoTitle".
Video description: "${videoDescription.isNotEmpty ? videoDescription : 'No description available'}".

Your role:
- Answer questions related to this video topic clearly and simply
- Give examples when helpful
- Keep responses concise (2-4 sentences unless more detail is needed)
- Be encouraging and supportive to the student
- If the question is unrelated to the topic, gently redirect them'''
        },
        ...chatHistory,
        {
          'role': 'user',
          'content': studentQuestion,
        },
      ];

      final response = await http.post(
        Uri.parse(_groqUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'llama-3.3-70b-versatile', // ✅ best free model on Groq
          'messages': messages,
          'max_tokens': 500,
          'temperature': 0.7,
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final reply =
            data['choices'][0]['message']['content'] as String;
        return reply.trim();
      } else {
        debugPrint('Groq Error: ${response.statusCode}');
        debugPrint('Body: ${response.body}');
        final error = jsonDecode(response.body);
        final message =
            error['error']?['message'] ?? 'Failed to get response';
        return 'Error: $message';
      }
    } on Exception catch (e) {
      debugPrint('Chatbot Error: $e');
      if (e.toString().contains('TimeoutException')) {
        return 'Request timed out. Please try again.';
      }
      return 'Network error. Please check your connection and try again.';
    }
  }

  /// Web fallback response (to avoid CORS issues)
  static String _generateWebFallbackResponse(
    String videoTitle,
    String studentQuestion,
  ) {
    debugPrint('ℹ️ Using web fallback chatbot response');
    
    // Simple keyword-based responses for web
    final lowerQuestion = studentQuestion.toLowerCase();
    
    if (lowerQuestion.contains('summary') ||
        lowerQuestion.contains('what') ||
        lowerQuestion.contains('about')) {
      return 'This video covers $videoTitle. Based on what you\'ve seen, please share your thoughts and I\'ll help clarify any concepts.';
    } else if (lowerQuestion.contains('how') ||
        lowerQuestion.contains('example')) {
      return 'Great question! Try applying the concepts from the video to your own experience. Can you think of a real-world example?';
    } else if (lowerQuestion.contains('why') ||
        lowerQuestion.contains('important')) {
      return 'This is important for understanding $videoTitle better. It helps build a strong foundation for advanced topics.';
    } else if (lowerQuestion.contains('difficult') ||
        lowerQuestion.contains('confused')) {
      return 'Don\'t worry! Review the video section again, take notes, and try breaking the concept into smaller parts. Feel free to ask more specific questions!';
    } else {
      return 'That\'s a good question about $videoTitle! Based on what you learned in the video, think about how this relates to the main concepts covered.';
    }
  }

  static bool isRelevantQuestion(String question) {
    final keywords = [
      'what', 'how', 'why', 'explain', 'understand',
      'mean', 'help', 'confused', 'clarify', 'example',
      'can', 'could', 'would', 'question',
    ];
    return keywords.any(
        (keyword) => question.toLowerCase().contains(keyword));
  }
}






