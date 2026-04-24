import 'package:flutter/material.dart';
import './student_assessment_screen.dart';

class AssessmentResultsScreen extends StatefulWidget {
  const AssessmentResultsScreen({
    required this.courseId,
    required this.courseTitle,
    required this.result,
    super.key,
  });
  final String courseId;
  final String courseTitle;
  final Map<String, dynamic> result;

  @override
  State<AssessmentResultsScreen> createState() =>
      _AssessmentResultsScreenState();
}

class _AssessmentResultsScreenState extends State<AssessmentResultsScreen> {
  late bool _isPassed;
  late int _score;
  late int _correctAnswers;
  late int _totalQuestions;
  late List<dynamic> _details;

  @override
  void initState() {
    super.initState();
    final resultData = widget.result['result'] as Map<String, dynamic>;
    _isPassed = resultData['passed'] as bool;
    _score = resultData['score'] as int;
    _correctAnswers = resultData['correctAnswers'] as int;
    _totalQuestions = resultData['totalQuestions'] as int;
    _details = widget.result['details'] as List<dynamic>;
  }

  void _retryAssessment() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => StudentAssessmentScreen(
          courseId: widget.courseId,
          courseTitle: widget.courseTitle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Assessment Results'),
            elevation: 0,
            automaticallyImplyLeading: false,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Result Header
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: _isPassed ? Colors.green : Colors.red,
                  child: Padding(
                    padding: const EdgeInsets.all(30),
                    child: Column(
                      children: [
                        // Score Circle
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.2),
                            border: Border.all(
                              color: Colors.white,
                              width: 3,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '$_score%',
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Status
                        Text(
                          _isPassed
                              ? '🎉 Assessment Passed!'
                              : '❌ Assessment Failed',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),

                        // Score Details
                        Text(
                          '$_correctAnswers out of $_totalQuestions '
                          'questions correct',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Stats
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: 'Score',
                        value: '$_score%',
                        icon: Icons.trending_up,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        title: 'Correct',
                        value: '$_correctAnswers/$_totalQuestions',
                        icon: Icons.check_circle,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        title: 'Status',
                        value: _isPassed ? 'PASS' : 'FAIL',
                        icon: _isPassed ? Icons.check : Icons.close,
                        color: _isPassed ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Message
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _isPassed ? Colors.green[50] : Colors.red[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _isPassed ? Colors.green[200]! : Colors.red[200]!,
                    ),
                  ),
                  child: Text(
                    _isPassed
                        ? '${widget.result['message']}\n'
                            'You have successfully completed the '
                            'assessment for this course!'
                        : '${widget.result['message']}\n'
                            'You need to answer all questions correctly to '
                            'pass. Please review and try again.',
                    style: TextStyle(
                      fontSize: 14,
                      color: _isPassed ? Colors.green[700] : Colors.red[700],
                      height: 1.6,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 24),

                // Question Review
                const Text(
                  'Question Review',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                // Reviews
                ..._details.asMap().entries.map(
                  (entry) {
                    final index = entry.key;
                    final detail = entry.value as Map<String, dynamic>;
                    final isCorrect = detail['isCorrect'] as bool;

                    return Card(
                      elevation: 1,
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color:
                              isCorrect ? Colors.green[200]! : Colors.red[200]!,
                          width: 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Question header
                            Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isCorrect
                                        ? Colors.green[100]
                                        : Colors.red[100],
                                  ),
                                  child: Center(
                                    child: Icon(
                                      isCorrect ? Icons.check : Icons.close,
                                      color:
                                          isCorrect ? Colors.green : Colors.red,
                                      size: 18,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Question ${index + 1}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        detail['question'] ?? '',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Your answer
                            _AnswerRow(
                              label: 'Your Answer:',
                              answer:
                                  detail['selectedOption'] ?? 'Not answered',
                              isCorrect: isCorrect,
                            ),

                            if (!isCorrect) ...[
                              const SizedBox(height: 8),
                              _AnswerRow(
                                label: 'Correct Answer:',
                                answer: detail['correctOption'] ?? 'Unknown',
                                isCorrect: true,
                              ),
                            ],

                            // Explanation
                            if (detail['explanation'] != null &&
                                (detail['explanation'] as String)
                                    .isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.blue[50],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Explanation:',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue[700],
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      detail['explanation'] as String,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.blue[900],
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),

                // Action Buttons
                if (!_isPassed)
                  ElevatedButton(
                    onPressed: _retryAssessment,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: Colors.blue,
                    ),
                    child: const Text(
                      'Retry Assessment',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  )
                else
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: Colors.green,
                    ),
                    child: const Text(
                      'Back to Courses',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
}

class _AnswerRow extends StatelessWidget {
  const _AnswerRow({
    required this.label,
    required this.answer,
    required this.isCorrect,
  });
  final String label;
  final String answer;
  final bool isCorrect;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isCorrect ? Colors.green[50] : Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isCorrect ? Colors.green[200]! : Colors.red[200]!,
                ),
              ),
              child: Text(
                answer,
                style: TextStyle(
                  fontSize: 13,
                  color: isCorrect ? Colors.green[800] : Colors.red[800],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      );
}
