import 'package:flutter/material.dart';
import '../models/quiz_models.dart';
import '../services/quiz_service.dart';
import 'quiz_results_screen.dart';

/// Interactive Quiz Screen
/// Displays questions one by one with answer selection and progress tracking
class AIQuizScreen extends StatefulWidget {
  const AIQuizScreen({
    required this.courseId,
    required this.lessonId,
    required this.lessonTitle,
    required this.videoUrl,
    required this.lessonDescription,
    super.key,
  });

  final String courseId;
  final String lessonId;
  final String lessonTitle;
  final String videoUrl;
  final String lessonDescription;

  @override
  State<AIQuizScreen> createState() => _AIQuizScreenState();
}

class _AIQuizScreenState extends State<AIQuizScreen> {
  final QuizService _quizService = QuizService();

  Quiz? _quiz;
  bool _isLoading = true;
  String? _error;

  int _currentQuestionIndex = 0;
  final Map<String, String> _selectedAnswers = {};
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  /// Load or generate quiz
  Future<void> _loadQuiz() async {
    try {
      setState(() => _isLoading = true);

      // First, try to get existing quiz
      var quiz = await _quizService.getQuiz(
        courseId: widget.courseId,
        lessonId: widget.lessonId,
      );

      // If no quiz exists, generate one
      if (quiz == null) {
        debugPrint('📝 No existing quiz. Generating new quiz...');
        final quizJson = await _quizService.generateQuizFromVideo(
          courseId: widget.courseId,
          lessonId: widget.lessonId,
          videoUrl: widget.videoUrl,
          lessonTitle: widget.lessonTitle,
          lessonDescription: widget.lessonDescription,
        );

        if (quizJson != null) {
          quiz = Quiz.fromJson(quizJson);
        }
      }

      if (quiz == null) {
        setState(() {
          _error = 'Failed to load or generate quiz. Please try again.';
          _isLoading = false;
        });
        return;
      }

      // Initialize answer map
      for (final question in quiz.questions) {
        _selectedAnswers[question.id] = '';
      }

      setState(() {
        _quiz = quiz;
        _isLoading = false;
      });
    } on Exception catch (error) {
      setState(() {
        _error = 'Error loading quiz: $error';
        _isLoading = false;
      });
    }
  }

  /// Select an answer for current question
  void _selectAnswer(String answer) {
    if (_quiz == null) {
      return;
    }
    final questionId = _quiz!.questions[_currentQuestionIndex].id;
    setState(() {
      _selectedAnswers[questionId] = answer;
    });
  }

  /// Move to next question
  void _nextQuestion() {
    if (_currentQuestionIndex < (_quiz?.questions.length ?? 0) - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    }
  }

  /// Move to previous question
  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
    }
  }

  /// Submit quiz and get results
  Future<void> _submitQuiz() async {
    if (_quiz == null) {
      return;
    }

    // Check if all questions answered
    if (_selectedAnswers.values.any((answer) => answer.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please answer all questions before submitting'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final submission = await _quizService.submitQuiz(
        courseId: widget.courseId,
        lessonId: widget.lessonId,
        answers: _selectedAnswers,
      );

      if (submission != null && mounted) {
        // Navigate to results screen
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => QuizResultsScreen(submission: submission),
          ),
        );
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to submit quiz. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } on Exception catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error submitting quiz: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black87,
        appBar: AppBar(
          backgroundColor: Colors.black,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text('AI Quiz'),
          bottom: _quiz != null
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(4),
                  child: LinearProgressIndicator(
                    value: (_currentQuestionIndex + 1) / _quiz!.totalQuestions,
                    minHeight: 4,
                    backgroundColor: Colors.grey[700],
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.red),
                  ),
                )
              : null,
        ),
        body: _buildBody(),
      );

  Widget _buildBody() {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_error != null) {
      return _buildErrorState();
    }

    if (_quiz == null || _quiz!.questions.isEmpty) {
      return _buildErrorState();
    }

    return _buildQuizContent();
  }

  /// Loading indicator
  Widget _buildLoadingState() => const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
            ),
            SizedBox(height: 16),
            Text(
              'Loading or generating quiz...',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      );

  /// Error display
  Widget _buildErrorState() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 64),
            const SizedBox(height: 16),
            Text(
              _error ?? 'An error occurred',
              style: const TextStyle(color: Colors.white, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadQuiz,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
            ),
          ],
        ),
      );

  /// Main quiz content
  Widget _buildQuizContent() {
    final question = _quiz!.questions[_currentQuestionIndex];

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quiz info header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Question ${_currentQuestionIndex + 1} of '
                        '${_quiz!.totalQuestions}',
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${((_currentQuestionIndex + 1) / _quiz!.totalQuestions * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_selectedAnswers.values.where((v) => v.isNotEmpty).length} of '
                    '${_quiz!.totalQuestions} answered',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Difficulty badge
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getDifficultyColor(question.difficulty ?? 'beginner')
                      .withValues(alpha: 0.2),
                  border: Border.all(
                    color:
                        _getDifficultyColor(question.difficulty ?? 'beginner'),
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  question.difficulty?.toUpperCase() ?? 'BEGINNER',
                  style: TextStyle(
                    color:
                        _getDifficultyColor(question.difficulty ?? 'beginner'),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Question
            Text(
              question.question,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 24),

            // Answer options
            ...List.generate(
              question.options.length,
              (index) => _buildOptionButton(
                option: question.options[index],
                isSelected:
                    _selectedAnswers[question.id] == question.options[index],
                onTap: () => _selectAnswer(question.options[index]),
              ),
            ),
            const SizedBox(height: 32),

            // Navigation buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed:
                        _currentQuestionIndex > 0 ? _previousQuestion : null,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Previous'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: Colors.grey[800],
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed:
                        _currentQuestionIndex < _quiz!.questions.length - 1
                            ? _nextQuestion
                            : null,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Next'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: Colors.grey[800],
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Submit button
            if (_currentQuestionIndex == _quiz!.questions.length - 1)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _submitQuiz,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Icon(Icons.check),
                  label: Text(_isSubmitting ? 'Submitting...' : 'Submit Quiz'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Build individual option button
  Widget _buildOptionButton({
    required String option,
    required bool isSelected,
    required VoidCallback onTap,
  }) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.red.withValues(alpha: 0.2)
                    : Colors.grey[900],
                border: Border.all(
                  color: isSelected ? Colors.red : Colors.grey[700]!,
                  width: isSelected ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? Colors.red : Colors.grey[600]!,
                      ),
                      color: isSelected ? Colors.red : Colors.transparent,
                    ),
                    child: isSelected
                        ? const Icon(
                            Icons.check,
                            size: 14,
                            color: Colors.white,
                          )
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      option,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  /// Get color for difficulty badge
  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return Colors.green;
      case 'intermediate':
        return Colors.orange;
      case 'advanced':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }
}
