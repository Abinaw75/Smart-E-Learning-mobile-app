class AssessmentQuestion {
  AssessmentQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.explanation,
    this.userAnswerIndex,
    this.isCorrect,
  });

  factory AssessmentQuestion.fromJson(Map<String, dynamic> json) =>
      AssessmentQuestion(
        id: json['id'] ?? 0,
        question: json['question'] ?? '',
        options: List<String>.from(json['options'] ?? []),
        correctAnswerIndex: json['correctAnswerIndex'] ?? 0,
        explanation: json['explanation'] ?? '',
      );
  final int id;
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final String explanation;
  int? userAnswerIndex;
  bool? isCorrect;

  Map<String, dynamic> toJson() => {
        'id': id,
        'question': question,
        'options': options,
        'correctAnswerIndex': correctAnswerIndex,
        'explanation': explanation,
        'userAnswerIndex': userAnswerIndex,
        'isCorrect': isCorrect,
      };
}

class Assessment {
  Assessment({
    required this.id,
    required this.lessonId,
    required this.lessonTitle,
    required this.questions,
    required this.totalScore,
    required this.createdAt,
    this.userScore,
    this.attemptCount,
  });

  factory Assessment.fromJson(Map<String, dynamic> json) => Assessment(
        id: json['id'] ?? 0,
        lessonId: json['lessonId'] ?? 0,
        lessonTitle: json['lessonTitle'] ?? '',
        questions: (json['questions'] as List)
            .map((q) => AssessmentQuestion.fromJson(q))
            .toList(),
        totalScore: json['totalScore'] ?? 0,
        createdAt:
            DateTime.parse(json['createdAt'] ?? DateTime.now().toString()),
        userScore: json['userScore'],
        attemptCount: json['attemptCount'],
      );
  final int id;
  final int lessonId;
  final String lessonTitle;
  final List<AssessmentQuestion> questions;
  final int totalScore;
  final DateTime createdAt;
  int? userScore;
  int? attemptCount;

  double getPercentage() {
    if (userScore == null || totalScore == 0) {
      return 0;
    }
    return userScore! / totalScore * 100;
  }

  bool isPassed() => getPercentage() >= 60.0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'lessonId': lessonId,
        'lessonTitle': lessonTitle,
        'questions': questions.map((q) => q.toJson()).toList(),
        'totalScore': totalScore,
        'createdAt': createdAt.toIso8601String(),
        'userScore': userScore,
        'attemptCount': attemptCount,
      };
}
