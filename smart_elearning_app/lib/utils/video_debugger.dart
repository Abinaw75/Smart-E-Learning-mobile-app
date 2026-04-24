import 'package:flutter/material.dart';

/// Video debugging utilities for Flutter YouTube player
class VideoDebugger {
  /// Test different YouTube URL formats
  static List<VideoTestCase> getTestCases() => [
        VideoTestCase(
          name: 'youtu.be (RECOMMENDED)',
          videoId: '1gDhl4leEzA',
          url: 'https://youtu.be/1gDhl4leEzA',
          description: 'Shortest URL format, always reliable',
          color: Colors.green,
        ),
        VideoTestCase(
          name: 'youtu.be with params',
          videoId: '1gDhl4leEzA',
          url: 'https://youtu.be/1gDhl4leEzA?si=jR5Z3DqK8W9X4M',
          description: 'With share timestamp params',
          color: Colors.green,
        ),
        VideoTestCase(
          name: 'watch?v= format',
          videoId: '1gDhl4leEzA',
          url: 'https://www.youtube.com/watch?v=1gDhl4leEzA',
          description: 'Traditional YouTube URL',
          color: Colors.blue,
        ),
        VideoTestCase(
          name: 'embed format (FAILS)',
          videoId: '1gDhl4leEzA',
          url: 'https://www.youtube.com/embed/1gDhl4leEzA',
          description: 'WRONG - Most players cannot use this',
          color: Colors.red,
        ),
        VideoTestCase(
          name: 'Popular test video',
          videoId: 'dQw4w9WgXcQ',
          url: 'https://youtu.be/dQw4w9WgXcQ',
          description: 'Always available, good for testing',
          color: Colors.purple,
        ),
      ];

  /// Validate YouTube URL and extract video ID
  static Map<String, dynamic> validateUrl(String url) {
    try {
      if (url.isEmpty) {
        return {
          'isValid': false,
          'message': 'URL is empty',
          'videoId': null,
        };
      }

      // Extract video ID
      String? videoId;

      if (url.contains('youtu.be/')) {
        final parts = url.split('youtu.be/');
        if (parts.length > 1) {
          videoId = parts[1].split('?').first.split('&').first;
        }
      } else if (url.contains('youtube.com/watch?v=')) {
        final parts = url.split('v=');
        if (parts.length > 1) {
          videoId = parts[1].split('&').first;
        }
      } else if (url.contains('youtube.com/embed/')) {
        final parts = url.split('youtube.com/embed/');
        if (parts.length > 1) {
          videoId = parts[1].split('?').first;
        }
      }

      if (videoId == null || videoId.isEmpty) {
        return {
          'isValid': false,
          'message': 'Could not extract video ID',
          'videoId': null,
          'url': url,
        };
      }

      // Check video ID is valid (11 chars, alphanumeric + _ -)
      final isValidId = RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(videoId);

      return {
        'isValid': isValidId,
        'message': isValidId ? 'Valid video ID' : 'Invalid video ID format',
        'videoId': videoId,
        'videoIdLength': videoId.length,
        'url': url,
        'urlFormat': _detectFormat(url),
      };
    } on Exception catch (e) {
      return {
        'isValid': false,
        'message': 'Error validating URL: $e',
        'videoId': null,
      };
    }
  }

  /// Detect URL format
  static String _detectFormat(String url) {
    if (url.contains('youtu.be')) {
      return 'youtu.be (RECOMMENDED)';
    }
    if (url.contains('youtube.com/watch')) {
      return 'watch?v= (GOOD)';
    }
    if (url.contains('youtube.com/embed')) {
      return 'embed (PROBLEMATIC)';
    }
    if (url.contains('youtube.com')) {
      return 'youtube.com (OTHER)';
    }
    return 'UNKNOWN';
  }

  /// Get all current course videos from Firestore format
  static List<String> getSampleFirestoreUrls() => [
        'https://youtu.be/dQw4w9WgXcQ', // ✅ GOOD
        'https://youtu.be/8KrtcqB9nOg', // ✅ GOOD
        'https://youtu.be/9bNi6ADzQEI', // ✅ GOOD
        'https://www.youtube.com/embed/dQw4w9WgXcQ', // ❌ BAD
        'https://www.youtube.com/watch?v=dQw4w9WgXcQ', // ✅ GOOD
      ];
}

/// Test case for video playback
class VideoTestCase {
  VideoTestCase({
    required this.name,
    required this.videoId,
    required this.url,
    required this.description,
    required this.color,
  });
  final String name;
  final String videoId;
  final String url;
  final String description;
  final Color color;
}

/// Video diagnostics widget
class VideoDiagnosticsWidget extends StatelessWidget {
  const VideoDiagnosticsWidget({
    this.currentUrl,
    super.key,
  });
  final String? currentUrl;

  @override
  Widget build(BuildContext context) {
    final testCases = VideoDebugger.getTestCases();

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🔍 Video Diagnostics',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (currentUrl != null) ...[
              const Text(
                'Current URL Analysis:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _buildUrlAnalysis(currentUrl!),
              const SizedBox(height: 24),
            ],
            const Text(
              'Test Cases (Click to Test):',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...testCases
                .map((testCase) => _buildTestCaseCard(context, testCase)),
          ],
        ),
      ),
    );
  }

  Widget _buildUrlAnalysis(String url) {
    final validation = VideoDebugger.validateUrl(url);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: validation['isValid'] ? Colors.green[50] : Colors.red[50],
        border: Border.all(
          color: validation['isValid'] ? Colors.green : Colors.red,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            validation['isValid'] ? '✅ Valid URL' : '❌ Invalid URL',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color:
                  validation['isValid'] ? Colors.green[700] : Colors.red[700],
            ),
          ),
          const SizedBox(height: 8),
          _buildAnalysisRow('Format', validation['urlFormat'] ?? 'Unknown'),
          if (validation['videoId'] != null)
            _buildAnalysisRow('Video ID', validation['videoId']),
          if (validation['videoIdLength'] != null)
            _buildAnalysisRow(
                'ID Length', '${validation['videoIdLength']} chars'),
          _buildAnalysisRow('Status', validation['message']),
        ],
      ),
    );
  }

  Widget _buildAnalysisRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Text('$label: ',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );

  Widget _buildTestCaseCard(BuildContext context, VideoTestCase testCase) =>
      Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          leading: Container(
            width: 8,
            height: 60,
            color: testCase.color,
          ),
          title: Text(
            testCase.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                testCase.description,
                style: const TextStyle(fontSize: 12),
              ),
              Text(
                'ID: ${testCase.videoId}',
                style: const TextStyle(
                  fontSize: 11,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          trailing: const Icon(Icons.play_arrow),
          onTap: () {
            // Notify parent to play this video
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Testing: ${testCase.name}'),
                duration: const Duration(seconds: 1),
              ),
            );
          },
        ),
      );
}
