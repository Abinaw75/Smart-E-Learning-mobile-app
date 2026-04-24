import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/assessment_model.dart';
import '../models/lesson_model.dart';

class AIAssessmentService {
  // Replace with your actual API key
  static const String openAiApiKey = 'sk-your-api-key-here';
  static const String openAiBaseUrl =
      'https://api.openai.com/v1/chat/completions';

  /// Generate assessment questions using AI based on lesson content
  /// lessonTitle: The title of the lesson
  /// lessonDescription: Description of the lesson content
  /// numQuestions: Number of questions to generate (default: 15)
  static Future<Assessment?> generateAssessmentFromLesson(
    Lesson lesson, {
    int numQuestions = 15,
    String? apiKey,
  }) async {
    try {
      final prompt = _buildPrompt(lesson, numQuestions);
      final response = await _callOpenAI(prompt, apiKey ?? openAiApiKey);

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        final content = jsonResponse['choices'][0]['message']['content'];

        // Parse the AI response to extract questions
        final questions = _parseAIResponse(content);

        if (questions.isEmpty) {
          return null;
        }

        return Assessment(
          id: DateTime.now().millisecondsSinceEpoch,
          lessonId: lesson.id,
          lessonTitle: lesson.title,
          questions: questions,
          totalScore: questions.length * 10,
          createdAt: DateTime.now(),
          attemptCount: 0,
        );
      } else {
        debugPrint('Error: ${response.statusCode}');
        debugPrint('Response: ${response.body}');
        return null;
      }
    } on Exception catch (e) {
      debugPrint('Error generating assessment: $e');
      return null;
    }
  }

  /// Build the prompt for AI to generate questions
  static String _buildPrompt(Lesson lesson, int numQuestions) => '''
You are an expert educator. Generate exactly $numQuestions multiple-choice questions about the following lesson:

Lesson Title: ${lesson.title}
Duration: ${lesson.durationMinutes} minutes
Description: ${lesson.description}

Requirements:
1. Generate exactly $numQuestions questions
2. Each question must have 4 options (A, B, C, D)
3. Mark the correct answer clearly
4. Include a brief explanation for the correct answer
5. Make questions progressively harder from easy to hard
6. Questions should test understanding, not just memorization

Format the response as a JSON array with this structure:
[
  {
    "id": 1,
    "question": "Question text here?",
    "options": ["Option A", "Option B", "Option C", "Option D"],
    "correctAnswerIndex": 0,
    "explanation": "Why this is correct..."
  }
]

Generate the questions now:
''';

  /// Call OpenAI API
  static Future<http.Response> _callOpenAI(String prompt, String apiKey) => http
      .post(
        Uri.parse(openAiBaseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'system',
              'content': 'You are an expert educator. Generate '
                  'multiple-choice questions to assess student '
                  'understanding.'
            },
            {
              'role': 'user',
              'content': prompt,
            }
          ],
          'temperature': 0.7,
          'max_tokens': 2000,
        }),
      )
      .timeout(
        const Duration(seconds: 30),
        onTimeout: () =>
            throw Exception('OpenAI request timeout after 30 seconds'),
      );

  /// Parse AI response to extract questions
  static List<AssessmentQuestion> _parseAIResponse(String content) {
    try {
      // Extract JSON from the response
      final jsonStart = content.indexOf('[');
      final jsonEnd = content.lastIndexOf(']') + 1;

      if (jsonStart == -1 || jsonEnd == 0) {
        return [];
      }

      final jsonString = content.substring(jsonStart, jsonEnd);
      final List<dynamic> decoded = jsonDecode(jsonString);

      return decoded.asMap().entries.map((entry) {
        final idx = entry.key;
        final item = entry.value as Map<String, dynamic>;
        return AssessmentQuestion(
          id: idx + 1,
          question: item['question'] ?? '',
          options: List<String>.from(item['options'] ?? []),
          correctAnswerIndex: item['correctAnswerIndex'] ?? 0,
          explanation: item['explanation'] ?? '',
        );
      }).toList();
    } on Exception catch (e) {
      debugPrint('Error parsing AI response: $e');
      return [];
    }
  }

  /// Generate a summary of the assessment results
  static String generateResultsSummary(Assessment assessment) {
    final percentage = assessment.getPercentage();
    final isPassed = assessment.isPassed();
    final status = isPassed ? '✅ PASSED' : '❌ FAILED';

    return '''
Assessment Complete!

Lesson: ${assessment.lessonTitle}
Score: ${assessment.userScore}/${assessment.totalScore}
Percentage: ${percentage.toStringAsFixed(1)}%
Status: $status

${assessment.userScore! >= assessment.totalScore ? 'Excellent work! You have mastered this lesson.' : percentage >= 60 ? 'Good effort! Review the incorrect answers to improve.' : 'Keep practicing! This topic needs more study.'}
''';
  }
}
