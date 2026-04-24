import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
// import '../../models/assessment_model.dart'; // Currently unused
import '../../models/lesson_model.dart';
import '../../services/ai_assessment_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_widgets.dart';
import 'ai_assessment_screen.dart';

class AssessmentCompletionScreen extends StatefulWidget {
  const AssessmentCompletionScreen({
    required this.lesson,
    super.key,
    this.openAiApiKey,
  });
  final Lesson lesson;
  final String? openAiApiKey;

  @override
  State<AssessmentCompletionScreen> createState() =>
      _AssessmentCompletionScreenState();
}

class _AssessmentCompletionScreenState
    extends State<AssessmentCompletionScreen> {
  bool _isGenerating = false;
  String _generationMessage = '';

  void _generateAndStartAssessment() async {
    if (widget.openAiApiKey == null || widget.openAiApiKey!.isEmpty) {
      _showApiKeyDialog();
      return;
    }

    setState(() {
      _isGenerating = true;
      _generationMessage = 'Generating assessment questions...';
    });

    try {
      final assessment = await AIAssessmentService.generateAssessmentFromLesson(
        widget.lesson,
        numQuestions: 15,
        apiKey: widget.openAiApiKey,
      );

      if (!mounted) {
        return;
      }

      if (assessment != null) {
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => AIAssessmentScreen(assessment: assessment),
          ),
        );
      } else {
        setState(() {
          _isGenerating = false;
          _generationMessage = 'Failed to generate assessment. Please try '
              'again.';
        });
        _showErrorDialog(
            'Assessment Generation Failed',
            'Unable to generate assessment questions. Please check '
                'your API key and try again.');
      }
    } on Exception catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isGenerating = false;
        _generationMessage = 'Error: ${e.toString()}';
      });
      _showErrorDialog('Error', 'An error occurred: ${e.toString()}');
    }
  }

  void _showApiKeyDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('OpenAI API Key Required'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'To generate AI-powered assessments, please provide '
              'your OpenAI API key.',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              obscureText: true,
              decoration: const InputDecoration(
                hintText: 'sk-...',
                labelText: 'API Key',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Get API Key'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final apiKey = controller.text.trim();
              if (apiKey.isNotEmpty) {
                Navigator.pop(context);
                // Proceed with the API key
                setState(() {
                  _isGenerating = true;
                  _generationMessage = 'Generating assessment questions...';
                });
                _generateAndStartAssessment();
              }
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // final isDark = Theme.of(context).brightness == Brightness.dark; // Currently unused

    if (_isGenerating) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _generationMessage,
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'This may take a moment...',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: GradientBackground(
                colors: const [
                  AppTheme.primaryColor,
                  AppTheme.secondaryColor,
                ],
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        size: 80,
                        color: Colors.white,
                      ),
                    )
                        .animate()
                        .fadeIn(duration: 600.ms)
                        .scale(begin: const Offset(0.8, 0.8)),
                  ],
                ),
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Great Job! 🎉',
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 200.ms)
                      .slideY(begin: 0.2),
                  const SizedBox(height: 12),
                  Text(
                    'You have completed watching:',
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 300.ms)
                      .slideY(begin: 0.2),
                  const SizedBox(height: 16),
                  ProfessionalCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.video_library_rounded,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.lesson.title,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${widget.lesson.durationMinutes} '
                                    'minutes watched',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 400.ms)
                      .slideY(begin: 0.2),
                  const SizedBox(height: 32),
                  Text(
                    'Take Assessment',
                    style: Theme.of(context).textTheme.headlineSmall,
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 500.ms)
                      .slideX(begin: -0.2),
                  const SizedBox(height: 16),
                  Text(
                    'An AI-powered assessment will be generated based on '
                    'this video content to test your understanding. You\'ll '
                    'get 15 multiple-choice questions about what you just '
                    'learned.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 600.ms)
                      .slideX(begin: -0.2),
                  const SizedBox(height: 24),
                  // Assessment Benefits
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.primaryColor.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.lightbulb_outlined,
                              color: AppTheme.primaryColor,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Why Take This Assessment?',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildBenefit(
                            'Reinforce your learning with AI-generated '
                            'questions'),
                        const SizedBox(height: 8),
                        _buildBenefit('Get instant feedback on your answers'),
                        const SizedBox(height: 8),
                        _buildBenefit('Identify areas that need more practice'),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 700.ms)
                      .slideY(begin: 0.2),
                  const SizedBox(height: 32),
                  // Action Buttons
                  PrimaryButton(
                    label: 'Start Assessment',
                    onPressed: _generateAndStartAssessment,
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 800.ms)
                      .slideY(begin: 0.2),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Skip for Now'),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 900.ms)
                      .slideY(begin: 0.2),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefit(String text) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 18,
            color: AppTheme.primaryColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
          ),
        ],
      );
}
