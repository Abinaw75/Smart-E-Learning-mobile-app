import 'package:flutter/material.dart';
import '../../services/ai_quiz_service.dart';
import './quiz_explanation_screen.dart';

class QuizResultsScreen extends StatefulWidget {
  const QuizResultsScreen({
    required this.score,
    required this.total,
    required this.questions,
    required this.userAnswers,
    required this.videoTitle,
    required this.apiKey,
    super.key,
  });

  final int score;
  final int total;
  final List<QuizQuestion> questions;
  final List<int?> userAnswers;
  final String videoTitle;
  final String apiKey;

  @override
  State<QuizResultsScreen> createState() => _QuizResultsScreenState();
}

class _QuizResultsScreenState extends State<QuizResultsScreen> {
  late List<QuizQuestion> _wrongAnswers;

  @override
  void initState() {
    super.initState();
    _calculateWrongAnswers();
  }

  void _calculateWrongAnswers() {
    _wrongAnswers = [];
    for (var i = 0; i < widget.questions.length; i++) {
      if (widget.userAnswers[i] != widget.questions[i].correctAnswerIndex) {
        _wrongAnswers.add(widget.questions[i]);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final percentage = ((widget.score / widget.total) * 100).toStringAsFixed(0);
    final passed = widget.score >= (widget.total * 0.7);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Results'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Score Circle
              Center(
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        if (passed) Colors.green else Colors.orange,
                        if (passed)
                          Colors.green.shade700
                        else
                          Colors.orange.shade700,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$percentage%',
                        style: const TextStyle(
                          fontSize: 52,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '${widget.score}/${widget.total}',
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Message
              Text(
                passed ? '🎉 Great Job!' : '👍 Good Effort!',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                passed
                    ? 'You passed the quiz! Keep up the great work.'
                    : 'You have some areas to improve. Review the '
                        'explanations below.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 30),

              // Stats
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.check_circle,
                      color: Colors.green,
                      label: 'Correct',
                      value: widget.score.toString(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.cancel,
                      color: Colors.red,
                      label: 'Incorrect',
                      value: (widget.total - widget.score).toString(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              // Wrong Answers Section
              if (_wrongAnswers.isNotEmpty) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Questions to Review',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 16),
                ..._wrongAnswers.map((question) {
                  final answerIndex =
                      widget.userAnswers[widget.questions.indexOf(question)];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.red.shade200),
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.red.withValues(alpha: 0.05),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            question.question,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Your answer: '
                            '${question.options[answerIndex ?? 0]}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.red,
                            ),
                          ),
                          Text(
                            'Correct: '
                            '${question.options[question.correctAnswerIndex]}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 30),
              ],

              // Action Buttons
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: Colors.blue,
                  ),
                  onPressed: () {
                    if (_wrongAnswers.isEmpty) {
                      Navigator.pop(context);
                    } else {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => QuizExplanationScreen(
                            wrongAnswers: _wrongAnswers,
                            videoTitle: widget.videoTitle,
                            apiKey: widget.apiKey,
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.chat_bubble),
                  label: Text(
                    _wrongAnswers.isEmpty
                        ? 'Review Questions'
                        : 'Get AI Explanations',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Back to Video'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
}
