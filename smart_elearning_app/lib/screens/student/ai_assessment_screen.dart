import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/assessment_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_widgets.dart';

class AIAssessmentScreen extends StatefulWidget {
  const AIAssessmentScreen({
    required this.assessment,
    super.key,
  });
  final Assessment assessment;

  @override
  State<AIAssessmentScreen> createState() => _AIAssessmentScreenState();
}

class _AIAssessmentScreenState extends State<AIAssessmentScreen> {
  late Assessment _assessment;
  int _currentQuestionIndex = 0;
  bool _isCompleted = false;
  int _correctAnswers = 0;

  @override
  void initState() {
    super.initState();
    _assessment = Assessment(
      id: widget.assessment.id,
      lessonId: widget.assessment.lessonId,
      lessonTitle: widget.assessment.lessonTitle,
      questions: List.from(widget.assessment.questions),
      totalScore: widget.assessment.totalScore,
      createdAt: widget.assessment.createdAt,
    );
  }

  void _selectAnswer(int index) {
    if (_assessment.questions[_currentQuestionIndex].userAnswerIndex != null) {
      return;
    }

    setState(() {
      _assessment.questions[_currentQuestionIndex].userAnswerIndex = index;
      _assessment.questions[_currentQuestionIndex].isCorrect = index ==
          _assessment.questions[_currentQuestionIndex].correctAnswerIndex;

      if (_assessment.questions[_currentQuestionIndex].isCorrect!) {
        _correctAnswers++;
      }
    });
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _assessment.questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    } else {
      _completeAssessment();
    }
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
    }
  }

  void _completeAssessment() {
    _assessment.userScore = _correctAnswers * 10;
    _assessment.attemptCount = 1;
    setState(() {
      _isCompleted = true;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            _isCompleted ? 'Assessment Complete' : 'Assessment',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        body: _isCompleted ? _buildResultsScreen() : _buildQuestionScreen(),
      );

  Widget _buildQuestionScreen() {
    // final isDark = Theme.of(context).brightness == Brightness.dark; // Currently unused
    final question = _assessment.questions[_currentQuestionIndex];
    final progress = (_currentQuestionIndex + 1) / _assessment.questions.length;
    final answered = question.userAnswerIndex != null;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Progress indicator
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Question ${_currentQuestionIndex + 1} of '
                      '${_assessment.questions.length}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Text(
                      '${(progress * 100).toStringAsFixed(0)}%',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor:
                        AppTheme.primaryColor.withValues(alpha: 0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        AppTheme.primaryColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            // Question
            ProfessionalCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Question ${_currentQuestionIndex + 1}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    question.question,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2),
            const SizedBox(height: 24),
            // Options
            ...List.generate(
              question.options.length,
              (index) => _buildOptionButton(
                index,
                question.options[index],
                question,
              ),
            ),
            const SizedBox(height: 32),
            // Navigation Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Previous'),
                    onPressed:
                        _currentQuestionIndex > 0 ? _previousQuestion : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PrimaryButton(
                    label: _currentQuestionIndex ==
                            _assessment.questions.length - 1
                        ? 'Submit'
                        : 'Next',
                    onPressed: answered ? _nextQuestion : () {},
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionButton(
    int index,
    String option,
    AssessmentQuestion question,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = question.userAnswerIndex == index;
    final isCorrect = index == question.correctAnswerIndex;
    final isAnswered = question.userAnswerIndex != null;

    var backgroundColor =
        isDark ? AppTheme.darkCardBg.withValues(alpha: 0.5) : Colors.grey[100]!;
    var borderColor = Colors.transparent;
    final textColor = isDark ? AppTheme.darkText : AppTheme.lightText;

    if (isAnswered) {
      if (isCorrect) {
        backgroundColor = AppTheme.successColor.withValues(alpha: 0.15);
        borderColor = AppTheme.successColor;
      } else if (isSelected) {
        backgroundColor = AppTheme.errorColor.withValues(alpha: 0.15);
        borderColor = AppTheme.errorColor;
      }
    } else if (isSelected) {
      backgroundColor = AppTheme.primaryColor.withValues(alpha: 0.15);
      borderColor = AppTheme.primaryColor;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () => _selectAnswer(index),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: borderColor,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              // Option Label
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isAnswered
                      ? (isCorrect || isSelected
                          ? (isCorrect
                              ? AppTheme.successColor
                              : AppTheme.errorColor)
                          : borderColor == Colors.transparent
                              ? (isDark
                                  ? AppTheme.darkCardBg
                                  : Colors.grey[300]!)
                              : borderColor)
                      : (isSelected
                          ? AppTheme.primaryColor
                          : (isDark ? AppTheme.darkCardBg : Colors.grey[300]!)),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    String.fromCharCode(65 + index), // A, B, C, D
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isAnswered
                          ? (isCorrect || isSelected ? Colors.white : textColor)
                          : (isSelected ? Colors.white : textColor),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Option Text
              Expanded(
                child: Text(
                  option,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: textColor,
                  ),
                ),
              ),
              // Status Icon
              if (isAnswered && isSelected)
                Icon(
                  isCorrect ? Icons.check_circle : Icons.cancel,
                  color:
                      isCorrect ? AppTheme.successColor : AppTheme.errorColor,
                  size: 24,
                ),
            ],
          ),
        ),
      ),
    )
        .animate(delay: (index * 50).ms)
        .fadeIn(duration: 300.ms)
        .slideX(begin: 0.2);
  }

  Widget _buildResultsScreen() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final percentage = _assessment.getPercentage();
    final isPassed = _assessment.isPassed();
    final correctAnswers = _correctAnswers;
    final totalQuestions = _assessment.questions.length;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            // Score Display
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isPassed
                      ? [
                          AppTheme.successColor,
                          AppTheme.successColor.withValues(alpha: 0.7),
                        ]
                      : [
                          AppTheme.errorColor,
                          AppTheme.errorColor.withValues(alpha: 0.7),
                        ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Icon(
                    isPassed ? Icons.check_circle : Icons.error_outline,
                    size: 64,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isPassed ? 'Excellent!' : 'Keep Practicing',
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${percentage.toStringAsFixed(1)}%',
                    style: GoogleFonts.poppins(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '$correctAnswers out of $totalQuestions questions correct',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(duration: 600.ms)
                .scale(begin: const Offset(0.8, 0.8)),
            const SizedBox(height: 32),
            // Statistics
            Row(
              children: [
                Expanded(
                  child: MiniProfessionalCard(
                    icon: Icons.check_circle,
                    title: 'Correct',
                    value: '$correctAnswers',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MiniProfessionalCard(
                    icon: Icons.cancel,
                    title: 'Incorrect',
                    value: '${totalQuestions - correctAnswers}',
                  ),
                ),
              ],
            )
                .animate(delay: 200.ms)
                .fadeIn(duration: 600.ms)
                .slideY(begin: 0.2),
            const SizedBox(height: 24),
            // Feedback
            ProfessionalCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Feedback',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _getFeedbackMessage(percentage),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            )
                .animate(delay: 400.ms)
                .fadeIn(duration: 600.ms)
                .slideY(begin: 0.2),
            const SizedBox(height: 32),
            // Review Section
            Text(
              'Review Your Answers',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            ..._assessment.questions.asMap().entries.map(
                  (entry) => _buildReviewItem(entry.key, entry.value, isDark),
                ),
            const SizedBox(height: 32),
            // Action Buttons
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PrimaryButton(
                  label: 'Retake Assessment',
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to Lesson'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getFeedbackMessage(double percentage) {
    if (percentage == 100) {
      return 'Perfect score! You have completely mastered this '
          'lesson. Excellent work!';
    } else if (percentage >= 80) {
      return 'Great job! You have a strong understanding of the '
          'material. Review the incorrect answers for even better '
          'mastery.';
    } else if (percentage >= 60) {
      return 'Good effort! You have a solid understanding. Review '
          'the topics related to incorrect answers to improve '
          'further.';
    } else {
      return 'Keep practicing! Review the lesson material and try '
          'again to strengthen your understanding.';
    }
  }

  Widget _buildReviewItem(int index, AssessmentQuestion question, bool isDark) {
    final isCorrect = question.isCorrect ?? false;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ProfessionalCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Q${index + 1}: ${question.question}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Icon(
                  isCorrect ? Icons.check_circle : Icons.cancel,
                  color:
                      isCorrect ? AppTheme.successColor : AppTheme.errorColor,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Your answer: ${question.options[question.userAnswerIndex ?? 0]}',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: isDark ? AppTheme.darkHint : AppTheme.lightHint,
              ),
            ),
            if (!isCorrect) ...[
              const SizedBox(height: 8),
              Text(
                'Correct answer: '
                '${question.options[question.correctAnswerIndex]}',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppTheme.successColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Explanation',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    question.explanation,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
