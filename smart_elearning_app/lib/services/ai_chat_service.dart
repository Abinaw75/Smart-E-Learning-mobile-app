import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Service for AI-powered chatbot answering questions about videos
class AIChatService {
  // API Configuration - use OpenAI
  static const String openAiBaseUrl =
      'https://api.openai.com/v1/chat/completions';

  // You can set this via SharedPreferences in production
  static const String defaultApiKey = 'sk-your-api-key-here';

  /// Ask a question about video content and get AI response
  ///
  /// [videoTitle] - Title of the video
  /// [videoDescription] - Description/transcript of the video
  /// [userQuestion] - Question from student
  /// [courseContext] - Additional course context
  /// [apiKey] - OpenAI API key (optional, uses default if not provided)
  static Future<String> askVideoQuestion({
    required String videoTitle,
    required String videoDescription,
    required String userQuestion,
    String courseContext = '',
    String? apiKey,
  }) async {
    try {
      // Build context-aware prompt
      final systemPrompt = '''
You are an expert educational tutor assistant for an e-learning platform.
A student is watching a video lesson and has questions about it.

VIDEO TITLE: $videoTitle

VIDEO CONTENT/TRANSCRIPT:
$videoDescription

${courseContext.isNotEmpty ? '\nADDITIONAL CONTEXT:\n$courseContext' : ''}

Your role:
1. Answer questions directly related to the video content
2. Provide clear, concise explanations suitable for learners
3. If the question is not related to the video, politely redirect to video content
4. Give examples and break down complex concepts
5. Be encouraging and supportive

Guidelines:
- Keep responses concise (2-3 sentences for simple questions, more for complex ones)
- Use simple language at student level
- Reference specific parts of the video when relevant
- Suggest related concepts if helpful''';

      final response = await _callOpenAI(
        systemPrompt: systemPrompt,
        userMessage: userQuestion,
        apiKey: apiKey ?? defaultApiKey,
      );

      return response;
    } on Exception catch (e, stackTrace) {
      debugPrint('❌ Error in askVideoQuestion: $e\nStack: $stackTrace');
      return 'Sorry, I couldn\'t process your question. Please try again.';
    }
  }

  /// Generate suggested questions based on video content
  static Future<List<String>> generateSuggestedQuestions({
    required String videoTitle,
    required String videoDescription,
    String? apiKey,
  }) async {
    try {
      final prompt = '''
Based on this video content, generate 3 interesting questions that students might ask:

VIDEO: $videoTitle

CONTENT:
$videoDescription

Generate exactly 3 questions (one per line, without numbering). Make them thought-provoking but answerable from the content.''';

      final response = await _callOpenAI(
        systemPrompt: 'You are an educational question generator. '
            'Create clear, relevant questions.',
        userMessage: prompt,
        apiKey: apiKey ?? defaultApiKey,
      );

      return response
          .split('\n')
          .where((q) => q.trim().isNotEmpty)
          .take(3)
          .toList();
    } on Exception catch (e, stackTrace) {
      debugPrint('❌ Error generating questions: $e\nStack: $stackTrace');
      return [];
    }
  }

  /// Call OpenAI API with system and user messages
  static Future<String> _callOpenAI({
    required String systemPrompt,
    required String userMessage,
    required String apiKey,
  }) async {
    try {
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      };

      final body = jsonEncode({
        'model': 'gpt-3.5-turbo',
        'messages': [
          {'role': 'system', 'content': systemPrompt},
          {'role': 'user', 'content': userMessage},
        ],
        'max_tokens': 500,
        'temperature': 0.7,
      });

      debugPrint('📤 Sending request to OpenAI...');

      final response = await http
          .post(
            Uri.parse(openAiBaseUrl),
            headers: headers,
            body: body,
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () => throw Exception('Request timeout'),
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final message = (data['choices'] as List?)?.isNotEmpty ?? false
            ? data['choices'][0]['message']['content'] as String? ?? ''
            : '';

        debugPrint('✅ OpenAI response received: ${message.length} chars');
        return message.trim();
      } else {
        debugPrint('❌ OpenAI error: ${response.statusCode} - ${response.body}');
        throw Exception(
          'OpenAI API error: ${response.statusCode}',
        );
      }
    } on http.ClientException catch (e, stackTrace) {
      debugPrint('❌ Network error: $e\nStack: $stackTrace');
      throw Exception('Network error: $e');
    } on Exception catch (e, stackTrace) {
      debugPrint('❌ Unexpected error in _callOpenAI: $e\nStack: $stackTrace');
      rethrow;
    }
  }

  /// Validate API key format (basic check)
  static bool isValidApiKey(String apiKey) =>
      apiKey.startsWith('sk-') && apiKey.length > 20;
}
