import 'package:flutter/material.dart';
import '../../services/ai_quiz_service.dart';

class AIQuizScreen extends StatefulWidget {
  const AIQuizScreen({
    required this.videoTitle,
    required this.videoDescription,
    required this.apiKey,
    super.key,
  });

  final String videoTitle;
  final String videoDescription;
  final String apiKey;

  @override
  State<AIQuizScreen> createState() => _AIQuizScreenState();
}

class _AIQuizScreenState extends State<AIQuizScreen> {
  late Future<List<QuizQuestion>> _quizFuture;
  int _currentQuestionIndex = 0;
  int _score = 0;
  int? _selectedAnswer;
  bool _answeredQuestion = false;
  final List<int?> _userAnswers = [];
  bool _showExplanation = false;

  @override
  void initState() {
    super.initState();
    _quizFuture = _loadQuiz();
  }

  Future<List<QuizQuestion>> _loadQuiz() async =>
      AIQuizService.generateQuizFromVideo(
        videoTitle: widget.videoTitle,
        videoDescription: widget.videoDescription,
        apiKey: widget.apiKey,
      );

  void _selectAnswer(int index) {
    if (_answeredQuestion) {
      return;
    }

    setState(() {
      _selectedAnswer = index;
      _userAnswers.add(index);
      _answeredQuestion = true;
      _showExplanation = false;

      // Check if correct
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(
      //     content: Text(
      //       questions[_currentQuestionIndex].correctAnswerIndex == index
      //           ? '✓ Correct!'
      //           : '✗ Incorrect, try again!',
      //     ),
      //     duration: const Duration(milliseconds: 1500),
      //   ),
      // );
    });
  }

  void _showAnswerExplanation(List<QuizQuestion> questions) {
    setState(
      () {
        _showExplanation = true;
        if (_selectedAnswer ==
            questions[_currentQuestionIndex].correctAnswerIndex) {
          _score++;
        }
      },
    );
  }

  void _nextQuestion(List<QuizQuestion> questions) {
    if (_currentQuestionIndex < questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _selectedAnswer = null;
        _answeredQuestion = false;
        _showExplanation = false;
      });
    } else {
      _showResults(questions);
    }
  }

  void _showResults(List<QuizQuestion> questions) {
    Navigator.of(context).pushReplacementNamed(
      '/quiz_results',
      arguments: {
        'score': _score,
        'total': questions.length,
        'questions': questions,
        'userAnswers': _userAnswers,
        'videoTitle': widget.videoTitle,
        'apiKey': widget.apiKey,
      },
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('AI-Generated Quiz'),
          elevation: 0,
        ),
        body: FutureBuilder<List<QuizQuestion>>(
          future: _quizFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 20),
                    Text('Generating AI Quiz...'),
                  ],
                ),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, size: 50, color: Colors.red),
                      const SizedBox(height: 20),
                      const Text(
                        'Error Generating Quiz',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Error: ${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Go Back'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.warning, size: 50, color: Colors.orange),
                      const SizedBox(height: 20),
                      const Text(
                        'No Quiz Questions Generated',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text('Please check your API key and try again.'),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Go Back'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final questions = snapshot.data!;
            final currentQuestion = questions[_currentQuestionIndex];

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Progress
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Question ${_currentQuestionIndex + 1}/${questions.length}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Score: $_score',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: (_currentQuestionIndex + 1) / questions.length,
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Difficulty Badge
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: currentQuestion.difficulty == 'Easy'
                              ? Colors.green.withValues(alpha: 0.2)
                              : Colors.orange.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          currentQuestion.difficulty,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: currentQuestion.difficulty == 'Easy'
                                ? Colors.green
                                : Colors.orange,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Question
                    Text(
                      currentQuestion.question,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Options
                    ...List.generate(
                      currentQuestion.options.length,
                      (optionIndex) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GestureDetector(
                          onTap: _answeredQuestion
                              ? null
                              : () => _selectAnswer(optionIndex),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: _getOptionBorderColor(
                                  optionIndex,
                                  currentQuestion.correctAnswerIndex,
                                ),
                                width: _selectedAnswer == optionIndex ? 3 : 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              color: _getOptionBackgroundColor(
                                optionIndex,
                                currentQuestion.correctAnswerIndex,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _getOptionBgColor(
                                      optionIndex,
                                      currentQuestion.correctAnswerIndex,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      String.fromCharCode(
                                          65 + optionIndex), // A, B, C, D
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    currentQuestion.options[optionIndex],
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ),
                                if (_answeredQuestion &&
                                    optionIndex ==
                                        currentQuestion.correctAnswerIndex)
                                  const Icon(Icons.check_circle,
                                      color: Colors.green, size: 24),
                                if (_answeredQuestion &&
                                    optionIndex == _selectedAnswer &&
                                    optionIndex !=
                                        currentQuestion.correctAnswerIndex)
                                  const Icon(Icons.cancel,
                                      color: Colors.red, size: 24),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    if (!_answeredQuestion) const SizedBox(height: 30),

                    // Show Explanation Button
                    if (_answeredQuestion && !_showExplanation)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: Colors.blue,
                          ),
                          onPressed: () => _showAnswerExplanation(questions),
                          child: const Text(
                            'Show Explanation',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),

                    // Explanation Box
                    if (_showExplanation)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _selectedAnswer ==
                                  currentQuestion.correctAnswerIndex
                              ? Colors.green.withValues(alpha: 0.1)
                              : Colors.orange.withValues(alpha: 0.1),
                          border: Border.all(
                            color: _selectedAnswer ==
                                    currentQuestion.correctAnswerIndex
                                ? Colors.green
                                : Colors.orange,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  _selectedAnswer ==
                                          currentQuestion.correctAnswerIndex
                                      ? Icons.check_circle
                                      : Icons.info,
                                  color: _selectedAnswer ==
                                          currentQuestion.correctAnswerIndex
                                      ? Colors.green
                                      : Colors.orange,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _selectedAnswer ==
                                          currentQuestion.correctAnswerIndex
                                      ? 'Correct!'
                                      : 'Explanation',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: _selectedAnswer ==
                                            currentQuestion.correctAnswerIndex
                                        ? Colors.green
                                        : Colors.orange,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              currentQuestion.explanation,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),

                    if (_showExplanation) const SizedBox(height: 20),

                    // Next Button
                    if (_answeredQuestion)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: Colors.green,
                          ),
                          onPressed: () => _nextQuestion(questions),
                          child: Text(
                            _currentQuestionIndex == questions.length - 1
                                ? 'See Results'
                                : 'Next Question',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      );

  Color _getOptionBorderColor(int optionIndex, int correctIndex) {
    if (!_answeredQuestion) {
      return Colors.grey.shade300;
    }
    if (optionIndex == correctIndex) {
      return Colors.green;
    }
    if (_selectedAnswer == optionIndex) {
      return Colors.red;
    }
    return Colors.grey.shade300;
  }

  Color _getOptionBackgroundColor(int optionIndex, int correctIndex) {
    if (!_answeredQuestion) {
      if (_selectedAnswer == optionIndex) {
        return Colors.blue.withValues(alpha: 0.1);
      }
      return Colors.transparent;
    }
    if (optionIndex == correctIndex) {
      return Colors.green.withValues(alpha: 0.1);
    }
    if (_selectedAnswer == optionIndex) {
      return Colors.red.withValues(alpha: 0.1);
    }
    return Colors.transparent;
  }

  Color _getOptionBgColor(int optionIndex, int correctIndex) {
    if (!_answeredQuestion) {
      if (_selectedAnswer == optionIndex) {
        return Colors.blue;
      }
      return Colors.grey;
    }
    if (optionIndex == correctIndex) {
      return Colors.green;
    }
    if (_selectedAnswer == optionIndex) {
      return Colors.red;
    }
    return Colors.grey;
  }
}
