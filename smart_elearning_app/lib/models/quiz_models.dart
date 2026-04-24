/// Quiz Models for AI-powered quiz system
library;

class Quiz {
  Quiz({
    required this.quizId,
    required this.courseId,
    required this.lessonId,
    required this.lessonTitle,
    required this.totalQuestions,
    required this.difficulty,
    required this.estimatedTime,
    required this.questions,
  });

  /// Factory constructor to create Quiz from JSON (API response)
  factory Quiz.fromJson(Map<String, dynamic> json) {
    final questionsList = (json['questions'] as List?)
            ?.map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
            .toList() ??
        [];

    return Quiz(
      quizId: json['quizId'] ?? 'unknown',
      courseId: json['courseId'] ?? '',
      lessonId: json['lessonId'] ?? '',
      lessonTitle: json['lessonTitle'] ?? 'Quiz',
      totalQuestions: json['totalQuestions'] ?? 0,
      difficulty: json['difficulty'] ?? 'beginner',
      estimatedTime: json['estimatedTime'] ?? '5-10 minutes',
      questions: questionsList,
    );
  }

  /// Factory constructor to create Quiz from Firestore document
  factory Quiz.fromFirestore(String quizId, Map<String, dynamic> data) {
    final questionsList = (data['questions'] as List?)
            ?.map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
            .toList() ??
        [];

    return Quiz(
      quizId: quizId,
      courseId: data['courseId'] ?? '',
      lessonId: data['lessonId'] ?? '',
      lessonTitle: data['lessonTitle'] ?? 'Quiz',
      totalQuestions: data['totalQuestions'] ?? 0,
      difficulty: data['difficulty'] ?? 'beginner',
      estimatedTime: data['estimatedTime'] ?? '5-10 minutes',
      questions: questionsList,
    );
  }
  final String quizId;
  final String courseId;
  final String lessonId;
  final String lessonTitle;
  final int totalQuestions;
  final String difficulty;
  final String estimatedTime;
  final List<QuizQuestion> questions;

  /// Convert to JSON
  Map<String, dynamic> toJson() => {
        'quizId': quizId,
        'courseId': courseId,
        'lessonId': lessonId,
        'lessonTitle': lessonTitle,
        'totalQuestions': totalQuestions,
        'difficulty': difficulty,
        'estimatedTime': estimatedTime,
        'questions': questions.map((q) => q.toJson()).toList(),
      };
}

class QuizQuestion {
  QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    this.correctAnswer,
    this.explanation,
    this.difficulty,
  });

  /// Factory constructor from JSON
  factory QuizQuestion.fromJson(Map<String, dynamic> json) => QuizQuestion(
        id: json['id'] ?? '',
        question: json['question'] ?? '',
        options: List<String>.from(json['options'] as List? ?? []),
        correctAnswer: json['correctAnswer'],
        explanation: json['explanation'],
        difficulty: json['difficulty'],
      );
  final String id;
  final String question;
  final List<String> options;
  final String? correctAnswer; // Only available on server/results
  final String? explanation;
  final String? difficulty;

  /// Convert to JSON
  Map<String, dynamic> toJson() => {
        'id': id,
        'question': question,
        'options': options,
        'correctAnswer': correctAnswer,
        'explanation': explanation,
        'difficulty': difficulty,
      };
}

class QuizSubmission {
  QuizSubmission({
    required this.submissionId,
    required this.courseId,
    required this.lessonId,
    required this.quizId,
    required this.userId,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.scorePercentage,
    required this.passed,
    required this.submittedAt,
    required this.detailedResults,
  });

  /// Factory constructor from API JSON response
  factory QuizSubmission.fromJson(Map<String, dynamic> json) {
    final scoreData = json['score'] as Map<String, dynamic>? ?? {};
    final detailedResultsList = (json['detailedResults'] as List?)
            ?.map((r) => DetailedResult.fromJson(r as Map<String, dynamic>))
            .toList() ??
        [];

    return QuizSubmission(
      submissionId: json['submissionId'] ?? 'unknown',
      courseId: json['courseId'] ?? '',
      lessonId: json['lessonId'] ?? '',
      quizId: json['quizId'] ?? '',
      userId: json['userId'] ?? '',
      totalQuestions: (scoreData['totalQuestions'] as num?)?.toInt() ?? 0,
      correctAnswers: (scoreData['correctAnswers'] as num?)?.toInt() ?? 0,
      scorePercentage: double.parse(
        (scoreData['scorePercentage'] ?? '0').toString(),
      ),
      passed: (scoreData['passed'] as bool?) ?? false,
      submittedAt: json['submittedAt'] != null
          ? DateTime.parse(json['submittedAt'].toString())
          : DateTime.now(),
      detailedResults: detailedResultsList,
    );
  }

  /// Factory constructor from Firestore document
  factory QuizSubmission.fromFirestore(Map<String, dynamic> data) {
    final detailedResultsList = (data['detailedResults'] as List?)
            ?.map((r) => DetailedResult.fromJson(r as Map<String, dynamic>))
            .toList() ??
        [];

    return QuizSubmission(
      submissionId: data['submissionId'] ?? 'unknown',
      courseId: data['courseId'] ?? '',
      lessonId: data['lessonId'] ?? '',
      quizId: data['quizId'] ?? '',
      userId: data['userId'] ?? '',
      totalQuestions: (data['totalQuestions'] as num?)?.toInt() ?? 0,
      correctAnswers: (data['correctAnswers'] as num?)?.toInt() ?? 0,
      scorePercentage: (data['scorePercentage'] as num?)?.toDouble() ?? 0,
      passed: (data['passed'] as bool?) ?? false,
      submittedAt: data['submittedAt'] != null
          ? (data['submittedAt'] as dynamic).toDate()
          : DateTime.now(),
      detailedResults: detailedResultsList,
    );
  }
  final String submissionId;
  final String courseId;
  final String lessonId;
  final String quizId;
  final String userId;
  final int totalQuestions;
  final int correctAnswers;
  final double scorePercentage;
  final bool passed;
  final DateTime submittedAt;
  final List<DetailedResult> detailedResults;

  /// Get score grade (A, B, C, F, etc.)
  String getGrade() {
    if (scorePercentage >= 90) {
      return 'A';
    }
    if (scorePercentage >= 80) {
      return 'B';
    }
    if (scorePercentage >= 70) {
      return 'C';
    }
    if (scorePercentage >= 60) {
      return 'D';
    }
    return 'F';
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() => {
        'submissionId': submissionId,
        'courseId': courseId,
        'lessonId': lessonId,
        'quizId': quizId,
        'userId': userId,
        'totalQuestions': totalQuestions,
        'correctAnswers': correctAnswers,
        'scorePercentage': scorePercentage,
        'passed': passed,
        'submittedAt': submittedAt.toIso8601String(),
        'detailedResults': detailedResults.map((r) => r.toJson()).toList(),
      };
}

class DetailedResult {
  DetailedResult({
    required this.questionId,
    required this.question,
    required this.userAnswer,
    required this.correctAnswer,
    required this.isCorrect,
    required this.explanation,
  });

  /// Factory constructor from JSON
  factory DetailedResult.fromJson(Map<String, dynamic> json) => DetailedResult(
        questionId: json['questionId'] ?? '',
        question: json['question'] ?? '',
        userAnswer: json['userAnswer'] ?? '',
        correctAnswer: json['correctAnswer'] ?? '',
        isCorrect: json['isCorrect'] ?? false,
        explanation: json['explanation'] ?? '',
      );
  final String questionId;
  final String question;
  final String userAnswer;
  final String correctAnswer;
  final bool isCorrect;
  final String explanation;

  /// Convert to JSON
  Map<String, dynamic> toJson() => {
        'questionId': questionId,
        'question': question,
        'userAnswer': userAnswer,
        'correctAnswer': correctAnswer,
        'isCorrect': isCorrect,
        'explanation': explanation,
      };
}

class QuizStats {
  QuizStats({
    required this.totalAttempts,
    required this.passed,
    required this.averageScore,
    required this.passRate,
  });
  final int totalAttempts;
  final int passed;
  final double averageScore;
  final double passRate;
}
