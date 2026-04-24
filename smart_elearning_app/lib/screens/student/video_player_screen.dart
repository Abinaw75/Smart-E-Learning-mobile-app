import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/video_player.dart';
import './ai_quiz_screen.dart';
import './video_student_chatbot_screen.dart';

class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({
    required this.videoUrl,
    required this.courseTitle,
    this.courseId = '',
    this.videoTitle = 'Video',
    this.instructor = 'Unknown Instructor',
    this.description = 'No description available',
    this.videos = const [],
    super.key,
  });
  final String courseId;
  final String courseTitle;
  final String videoUrl;
  final String videoTitle;
  final String instructor;
  final String description;
  final List<Map<String, dynamic>> videos;

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  double _watchPercentage = 0;
  bool _videoCompleted = false;
  late SharedPreferences _prefs;
  bool _prefsInitialized = false;
  int _currentVideoIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadWatchProgress();
  }

  Future<void> _loadWatchProgress() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      _prefsInitialized = true;
      final saved = _prefs.getDouble(
            'watch_${widget.courseId}_$_currentVideoUrl',
          ) ??
          0.0;
      if (mounted) {
        setState(() {
          _watchPercentage = saved;
          _videoCompleted = saved >= 95;
        });
      }
      debugPrint(
        '📊 Loaded progress for $_currentVideoUrl: $saved%',
      );
    } on Exception catch (e) {
      debugPrint('⚠️ Error loading progress: $e');
    }
  }

  String get _currentVideoUrl {
    if (widget.videos.isNotEmpty && _currentVideoIndex < widget.videos.length) {
      return widget.videos[_currentVideoIndex]['videoUrl'] ?? widget.videoUrl;
    }
    return widget.videoUrl;
  }

  void _nextVideo() {
    if (_currentVideoIndex < widget.videos.length - 1) {
      setState(() {
        _currentVideoIndex++;
        _watchPercentage = 0;
        _videoCompleted = false;
      });
      debugPrint('⏭️ Moving to video ${_currentVideoIndex + 1}');
      _loadWatchProgress();
    }
  }

  void _previousVideo() {
    if (_currentVideoIndex > 0) {
      setState(() {
        _currentVideoIndex--;
        _watchPercentage = 0;
        _videoCompleted = false;
      });
      debugPrint('⏮️ Moving to video ${_currentVideoIndex + 1}');
      _loadWatchProgress();
    }
  }

  // ✅ Called by VideoPlayerWidget with real progress (0–100)
  void _onProgressUpdate(double percentage) {
    if (!mounted) {
      return;
    }
    setState(() {
      // Only move forward — never decrease progress
      if (percentage > _watchPercentage) {
        _watchPercentage = percentage.clamp(0, 100);
        _videoCompleted = _watchPercentage >= 95;
        if (_prefsInitialized) {
          _prefs.setDouble(
            'watch_${widget.courseId}_$_currentVideoUrl',
            _watchPercentage,
          );
          debugPrint(
            '💾 Saved progress: ${_watchPercentage.toStringAsFixed(1)}%',
          );
        }
      }
    });
  }

  String get _percentageDisplay => '${_watchPercentage.toStringAsFixed(1)}%';

  Future<void> _proceedToAIQuiz() async {
    if (_watchPercentage < 95) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please watch at least 95% of the video '
            '(${_watchPercentage.toStringAsFixed(1)}% watched)',
          ),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 3),
        ),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final apiKey = prefs.getString('openai_api_key');

    if (apiKey == null || apiKey.isEmpty) {
      _showAPIKeyDialog();
      return;
    }

    if (!mounted) {
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AIQuizScreen(
          videoTitle: widget.courseTitle,
          videoDescription: widget.description,
          apiKey: apiKey,
        ),
      ),
    );
  }

  void _showAPIKeyDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('OpenAI API Key Required'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AI Quiz generation requires an OpenAI API key. '
              'You can get one from:',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content:
                        Text('Visit: https://platform.openai.com/api-keys'),
                  ),
                );
              },
              icon: const Icon(Icons.link),
              label: const Text('Get API Key'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Paste your API key',
                hintText: 'sk-...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isNotEmpty) {
                final nav = Navigator.of(context);
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString(
                    'openai_api_key', controller.text.trim());
                if (!mounted) {
                  return;
                }
                nav.pop();
                await _proceedToAIQuiz();
              }
            },
            child: const Text('Save & Continue'),
          ),
        ],
      ),
    );
  }

  Future<void> _openChatbot() async {
    if (!mounted) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => VideoStudentChatbotScreen(
          videoTitle: widget.courseTitle,
          videoDescription: widget.description,
          courseId: widget.courseId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(widget.courseTitle),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ✅ Video Player — now receives onProgressUpdate
              VideoPlayerWidget(
                videoUrl: _currentVideoUrl,
                onProgressUpdate: _onProgressUpdate,
              ),

              // Video navigation (if multiple videos)
              if (widget.videos.isNotEmpty && widget.videos.length > 1)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 12),
                  color: Colors.grey[100],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton.icon(
                        onPressed:
                            _currentVideoIndex > 0 ? _previousVideo : null,
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Previous'),
                      ),
                      Text(
                        'Video ${_currentVideoIndex + 1} of '
                        '${widget.videos.length}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      ElevatedButton.icon(
                        onPressed:
                            _currentVideoIndex < widget.videos.length - 1
                                ? _nextVideo
                                : null,
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Next'),
                      ),
                    ],
                  ),
                ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Title
                    Text(
                      widget.courseTitle,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Instructor
                    Row(
                      children: [
                        const Icon(Icons.person, size: 16, color: Colors.grey),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            widget.instructor,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Description
                    Text(
                      widget.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 15),

                    // Watch Progress Card
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Watch Progress',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  _percentageDisplay,
                                  style: const TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: _watchPercentage / 100,
                                minHeight: 8,
                                backgroundColor: Colors.grey[300],
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  _videoCompleted
                                      ? Colors.green
                                      : Colors.blue,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _videoCompleted
                                  ? '✅ Video completed! Ready for assessment.'
                                  : 'Watch at least 95% to unlock assessment',
                              style: TextStyle(
                                fontSize: 12,
                                color: _videoCompleted
                                    ? Colors.green
                                    : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // AI Quiz button
                    ElevatedButton.icon(
                      onPressed: _proceedToAIQuiz,
                      icon: const Icon(Icons.psychology),
                      label: const Text('Generate AI Quiz'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Chatbot button
                    ElevatedButton.icon(
                      onPressed: _openChatbot,
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: const Text('Ask Questions & Doubts'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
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
