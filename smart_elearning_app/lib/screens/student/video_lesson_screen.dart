import 'package:flutter/material.dart';
// This file has been deprecated in favor of VideoPlayerScreen
// which uses the stable youtube_player_iframe package

class VideoLessonScreen extends StatefulWidget {
  const VideoLessonScreen({
    required this.lesson,
    super.key,
  });
  @Deprecated('Use VideoPlayerScreen instead')
  final dynamic lesson;

  @override
  State<VideoLessonScreen> createState() => _VideoLessonScreenState();
}

class _VideoLessonScreenState extends State<VideoLessonScreen> {
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Video Lesson')),
        body: const Center(
          child: Text(
              'This screen has been migrated. Please use VideoPlayerScreen instead.'),
        ),
      );
}
