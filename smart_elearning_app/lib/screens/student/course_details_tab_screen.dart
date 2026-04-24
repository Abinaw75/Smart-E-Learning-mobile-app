import 'package:flutter/material.dart';

import '../../models/course_model.dart';
import '../../screens/student/chatbot_screen.dart';
import '../../services/assessment_generator.dart';
import '../../widgets/video_player.dart';

// import 'package:youtube_player_flutter/youtube_player_flutter.dart'; // Currently unused

class CourseDetailsTabScreen extends StatefulWidget {
  const CourseDetailsTabScreen({
    required this.course,
    super.key,
  });
  final Course course;

  @override
  State<CourseDetailsTabScreen> createState() => _CourseDetailsTabScreenState();
}

class _CourseDetailsTabScreenState extends State<CourseDetailsTabScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final bool _videoWatched = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(widget.course.title),
          elevation: 0,
        ),
        body: Column(
          children: [
            // Tab Bar
            Container(
              color: Colors.white,
              child: TabBar(
                controller: _tabController,
                labelColor: Colors.blue,
                unselectedLabelColor: Colors.grey,
                indicatorColor: Colors.blue,
                indicatorWeight: 3,
                tabs: const [
                  Tab(
                    icon: Icon(Icons.play_circle_outline),
                    text: 'Video',
                  ),
                  Tab(
                    icon: Icon(Icons.quiz),
                    text: 'Assessment',
                  ),
                  Tab(
                    icon: Icon(Icons.description),
                    text: 'Description',
                  ),
                  Tab(
                    icon: Icon(Icons.chat_bubble_outline),
                    text: 'Chat',
                  ),
                ],
              ),
            ),
            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Video Tab
                  _buildVideoTab(),
                  // Assessment Tab
                  _buildAssessmentTab(),
                  // Description Tab
                  _buildDescriptionTab(),
                  // Chat Tab
                  ChatbotScreen(
                    courseTitle: widget.course.title,
                    courseDescription: widget.course.description,
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _buildVideoTab() {
    debugPrint('');
    debugPrint('═════════════════════════════════════════');
    debugPrint('📺 VIDEO TAB DEBUG - COURSE DATA:');
    debugPrint('   Title: ${widget.course.title}');
    debugPrint('   Video URL: "${widget.course.youtubeUrl}"');
    debugPrint('   URL Length: ${widget.course.youtubeUrl.length}');
    debugPrint('   URL is empty: ${widget.course.youtubeUrl.isEmpty}');
    final startsHttp = widget.course.youtubeUrl.startsWith('http');
    debugPrint('   URL starts http: $startsHttp');
    debugPrint('═════════════════════════════════════════');
    debugPrint('');

    if (widget.course.youtubeUrl.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.videocam_off_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No video available for this course',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Go to Courses screen and tap "Update Videos"',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          // Video Section
          if (widget.course.youtubeUrl.isNotEmpty)
            VideoPlayerWidget(
              videoUrl: widget.course.youtubeUrl,
            )
          else
            Container(
              height: 250,
              color: Colors.grey[900],
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.video_library_outlined,
                      size: 64,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'No video available',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.course.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.person, size: 18, color: Colors.grey),
                    const SizedBox(width: 8),
                    Text(
                      'by ${widget.course.instructor}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.star, size: 18, color: Colors.amber),
                    const SizedBox(width: 8),
                    Text(
                      '${widget.course.rating} '
                      '(${widget.course.enrollments} enrolled)',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssessmentTab() {
    final assessmentQuestions = AssessmentGenerator.generateAssessmentFromVideo(
      courseId: widget.course.id,
      videoTitle: widget.course.title,
      videoDescription: widget.course.description,
    );

    final difficulty =
        AssessmentGenerator.getDifficultyLevel(widget.course.title);
    final estimatedTime =
        AssessmentGenerator.getEstimatedTime(assessmentQuestions.length);

    if (!_videoWatched) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_outline,
                size: 80,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 24),
              Text(
                'Complete watching the video to unlock the assessment',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  _tabController.animateTo(0);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                ),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Watch Video'),
              ),
            ],
          ),
        ),
      );
    }

    // Assessment unlocked - show generated questions
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Assessment Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Assessment Unlocked',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          difficulty,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Auto-generated assessment based on video analysis',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.quiz, size: 16, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text(
                        '${assessmentQuestions.length} Questions',
                        style: const TextStyle(fontSize: 13),
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.timer, size: 16, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text(
                        '~$estimatedTime minutes',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Questions Preview
            const Text(
              'Assessment Questions',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...List.generate(
              assessmentQuestions.length,
              (index) {
                final question = assessmentQuestions[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Q${index + 1}: ${question.question}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...List.generate(
                        question.options.length,
                        (optionIndex) {
                          final isCorrect =
                              optionIndex == question.correctAnswerIndex;
                          return Padding(
                            padding: const EdgeInsets.only(left: 16, top: 4),
                            child: Row(
                              children: [
                                if (isCorrect)
                                  const Icon(Icons.check_circle,
                                      size: 16, color: Colors.green)
                                else
                                  Icon(Icons.radio_button_unchecked,
                                      size: 16, color: Colors.grey[400]),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    question.options[optionIndex],
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: isCorrect
                                          ? Colors.green
                                          : Colors.grey[700],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            // Start Assessment Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content:
                          Text('Assessment started! Answer all questions to '
                              'submit.'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.play_arrow),
                label: const Text(
                  'Start Assessment',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Info about auto-generation
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, size: 16, color: Colors.amber),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This assessment was automatically generated by '
                      'analyzing the video content and course '
                      'description.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.amber[900],
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDescriptionTab() => SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'About this course',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.course.description,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey[700],
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Course Details',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildDetailRow(
                icon: Icons.school,
                title: 'Department',
                value: widget.course.department,
              ),
              _buildDetailRow(
                icon: Icons.person,
                title: 'Instructor',
                value: widget.course.instructor,
              ),
              _buildDetailRow(
                icon: Icons.group,
                title: 'Enrolled',
                value: '${widget.course.enrollments} students',
              ),
              _buildDetailRow(
                icon: Icons.star,
                title: 'Rating',
                value: '${widget.course.rating}/5.0',
              ),
              const SizedBox(height: 24),
              const Text(
                'What you will learn',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildLearningPoint('Master core concepts and fundamentals'),
              _buildLearningPoint('Apply practical skills through projects'),
              _buildLearningPoint('Understand real-world applications'),
              _buildLearningPoint('Complete hands-on exercises'),
              const SizedBox(height: 20),
            ],
          ),
        ),
      );

  Widget _buildDetailRow({
    required IconData icon,
    required String title,
    required String value,
  }) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: Colors.blue, size: 24),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _buildLearningPoint(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.green.shade100,
              ),
              child: const Center(
                child: Icon(
                  Icons.check,
                  size: 14,
                  color: Colors.green,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      );
}
