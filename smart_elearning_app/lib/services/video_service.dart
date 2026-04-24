import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class VideoService {
  static const String baseUrl = 'http://10.0.2.2:5000/api';

  /// Validate video URL format and accessibility
  static Future<Map<String, dynamic>> validateVideoUrl(String url) async {
    try {
      // Check if URL is valid format
      if (!isValidUrl(url)) {
        return {
          'isValid': false,
          'message': 'Invalid URL format',
          'platform': 'unknown',
        };
      }

      // Detect video platform
      final platform = _detectPlatform(url);

      // Try to access the URL to verify it exists
      try {
        final response =
            await http.head(Uri.parse(url)).timeout(const Duration(seconds: 5));

        if (response.statusCode == 200 || response.statusCode == 302) {
          return {
            'isValid': true,
            'platform': platform,
            'message': 'Video URL is valid and accessible',
          };
        }
      } on Exception {
        // URL might still be valid even if HEAD request fails
        // (some servers don't support HEAD requests)
        return {
          'isValid': true, // Be lenient and allow it
          'platform': platform,
          'message': 'URL format is valid',
          'warning':
              'Could not verify accessibility, but URL format is correct',
        };
      }

      return {
        'isValid': false,
        'message': 'Could not access video URL',
        'platform': platform,
      };
    } on Exception catch (e) {
      return {
        'isValid': false,
        'message': 'Error validating URL: ${e.toString()}',
        'platform': 'unknown',
      };
    }
  }

  /// Check if URL format is valid
  static bool isValidUrl(String url) {
    try {
      Uri.parse(url);
      // Check if it's http or https
      return url.startsWith('http://') || url.startsWith('https://');
    } on Exception {
      return false;
    }
  }

  /// Detect video platform from URL
  static String _detectPlatform(String url) {
    if (url.contains('youtube.com') || url.contains('youtu.be')) {
      return 'YouTube';
    } else if (url.contains('vimeo.com')) {
      return 'Vimeo';
    } else if (url.contains('dailymotion.com')) {
      return 'Dailymotion';
    } else if (url.contains('mp4') ||
        url.contains('webm') ||
        url.contains('avi') ||
        url.contains('mov')) {
      return 'Direct Video';
    } else {
      return 'Video Stream';
    }
  }

  /// Detects the type of video (YouTube, MP4, or Unknown)
  static String detectVideoType(String? url) {
    if (url == null || url.isEmpty) {
      return 'unknown';
    }

    final lowerUrl = url.toLowerCase();

    // Check for YouTube URLs
    if (lowerUrl.contains('youtube.com') ||
        lowerUrl.contains('youtu.be') ||
        lowerUrl.contains('youtube-nocookie.com')) {
      return 'youtube';
    }

    // Check for direct video files
    if (lowerUrl.contains('.mp4') ||
        lowerUrl.contains('.mov') ||
        lowerUrl.contains('.avi') ||
        lowerUrl.contains('.mkv') ||
        lowerUrl.contains('.webm') ||
        lowerUrl.contains('.flv') ||
        lowerUrl.contains('.wmv')) {
      return 'mp4';
    }

    return 'unknown';
  }

  /// Extract video ID from URL
  static String? getVideoId(String url) {
    try {
      if (url.contains('youtube.com')) {
        final uri = Uri.parse(url);
        return uri.queryParameters['v'];
      } else if (url.contains('youtu.be')) {
        return url.split('/').last.split('?').first;
      } else if (url.contains('vimeo.com')) {
        final parts = url.split('/');
        return parts.last.split('?').first;
      }
    } on Exception {
      // Ignore parsing errors
    }
    return null;
  }

  /// Try to convert URL to ID using youtube_player_flutter's built-in method
  /// Returns null if not available or conversion fails
  static String? _tryConvertUrlToId(String url) {
    try {
      // youtube_player_flutter has a static method
      // YoutubePlayer.convertUrlToId() but we implement our own robust
      // extraction instead for compatibility
      return null; // Fallback to our custom extraction methods
    } on Exception catch (e, stackTrace) {
      debugPrint(
        '[VideoService] Conversion attempt failed: $e\nStack: '
        '$stackTrace',
      );
      return null;
    }
  }

  /// Extracts YouTube video ID from various URL formats using
  /// multiple strategies.
  /// Handles:
  /// - https://youtu.be/VIDEO_ID
  /// - https://youtu.be/VIDEO_ID?si=...
  /// - https://www.youtube.com/watch?v=VIDEO_ID
  /// - https://m.youtube.com/watch?v=VIDEO_ID
  /// - youtube.com/watch?v=VIDEO_ID
  /// - https://youtube.com/embed/VIDEO_ID
  /// - Just the video ID itself (11 chars alphanumeric + _ -)
  static String? extractYouTubeVideoId(String url) {
    try {
      if (url.isEmpty) {
        debugPrint('[VideoService] Empty URL provided');
        return null;
      }

      final cleanUrl = url.trim();
      debugPrint('[VideoService] Extracting ID from: $cleanUrl');

      // First try using youtube_player_flutter's built-in convertUrlToId
      try {
        final convertedId = _tryConvertUrlToId(cleanUrl);
        if (convertedId != null && convertedId.isNotEmpty) {
          debugPrint('[VideoService] ✓ Converted ID: $convertedId');
          return convertedId;
        }
      } on Exception catch (e, stackTrace) {
        debugPrint(
            '[VideoService] convertUrlToId failed: $e\nStack: $stackTrace');
      }

      // Strategy 1: Parse as URI and extract from query parameter
      try {
        final uri = Uri.parse(
          cleanUrl,
        );

        // youtube.com/watch?v=ID
        if (uri.queryParameters.containsKey('v')) {
          final videoId = uri.queryParameters['v'];
          if (videoId != null && videoId.isNotEmpty && videoId.length == 11) {
            debugPrint(
              '[VideoService] ✓ Extracted from v= parameter: '
              '$videoId',
            );
            return videoId;
          }
        }
      } on Exception catch (e, stackTrace) {
        debugPrint('[VideoService] URI parsing failed: $e\nStack: $stackTrace');
      }

      // Strategy 2: Regex pattern 1 - youtu.be/VIDEO_ID
      final youtuBePattern = RegExp(r'youtu\.be\/([a-zA-Z0-9_-]+)(?:\?|$)');
      final youtuBeMatch = youtuBePattern.firstMatch(cleanUrl);
      if (youtuBeMatch != null) {
        var videoId = youtuBeMatch.group(1) ?? '';
        // Clean up query parameters if any
        videoId = videoId.split('?').first.split('&').first;
        if (videoId.length >= 11) {
          videoId = videoId.substring(0, 11);
          if (RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(videoId)) {
            debugPrint('[VideoService] ✓ youtu.be pattern matched: $videoId');
            return videoId;
          }
        }
      }

      // Strategy 3: Regex pattern 2 - youtube.com/watch?v=VIDEO_ID
      final watchPattern = RegExp(
        r'youtube\.com/watch\?v=([a-zA-Z0-9_-]{11,})',
      );
      final watchMatch = watchPattern.firstMatch(cleanUrl);
      if (watchMatch != null) {
        var videoId = watchMatch.group(1) ?? '';
        if (videoId.length >= 11) {
          videoId = videoId.substring(0, 11);
          if (RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(videoId)) {
            debugPrint(
                '[VideoService] ✓ youtube.com/watch pattern matched: $videoId');
            return videoId;
          }
        }
      }

      // Strategy 4: Regex pattern 3 - youtube.com/embed/VIDEO_ID
      final embedPattern = RegExp(
        r'youtube\.com/embed/([a-zA-Z0-9_-]{11})',
      );
      final embedMatch = embedPattern.firstMatch(cleanUrl);
      if (embedMatch != null) {
        final videoId = embedMatch.group(1) ?? '';
        if (videoId.length == 11 &&
            RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(videoId)) {
          debugPrint(
              '[VideoService] ✓ youtube.com/embed pattern matched: $videoId');
          return videoId;
        }
      }

      // Strategy 5: Check if input is already a valid video ID
      if (RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(cleanUrl)) {
        debugPrint('[VideoService] ✓ Input is valid video ID: $cleanUrl');
        return cleanUrl;
      }

      debugPrint('[VideoService] ✗ Could not extract video ID from: $cleanUrl');
      return null;
    } on Exception catch (e, stackTrace) {
      final errorMsg = '[VideoService] ✗ Exception during extraction: '
          '$e\nStack: $stackTrace';
      debugPrint(errorMsg);
      return null;
    }
  }

  /// Validates YouTube URL and returns cleaned video ID
  static String? validateAndGetYouTubeId(String url) {
    if (!isValidUrl(url)) {
      return null;
    }
    return extractYouTubeVideoId(url);
  }

  /// Converts any YouTube URL format to a standard youtu.be URL
  static String? convertToStandardYouTubeUrl(String url) {
    final videoId = extractYouTubeVideoId(url);
    if (videoId == null) {
      return null;
    }
    return 'https://youtu.be/$videoId';
  }

  /// Get thumbnail URL for video (for YouTube)
  static String? getThumbnailUrl(String url, String platform) {
    final videoId = getVideoId(url);
    if (videoId != null && platform == 'YouTube') {
      return 'https://img.youtube.com/vi/$videoId/0.jpg';
    }
    return null;
  }

  /// Upload video URL to backend
  static Future<Map<String, dynamic>> uploadVideoUrl({
    required String title,
    required String videoUrl,
    required int durationMinutes,
    required String description,
    required String department,
    required String? token,
  }) async {
    try {
      // Save video directly to Firestore
      final firestore = FirebaseFirestore.instance;

      // Add to courses collection
      await firestore.collection('courses').add({
        'title': title,
        'youtubeUrl': videoUrl,
        'duration': durationMinutes,
        'description': description,
        'platform': _detectPlatform(videoUrl),
        'status': 'Approved',
        'department': department,
        'instructor': 'Unknown',
        'createdAt': DateTime.now(),
      });

      return {
        'success': true,
        'message': 'Video uploaded successfully',
      };
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Error uploading video: ${e.toString()}',
      };
    }
  }

  /// Get list of uploaded videos
  static Future<Map<String, dynamic>> getUploadedVideos({
    required String? token,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/videos/list'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': jsonDecode(response.body),
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to fetch videos',
        };
      }
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Error fetching videos: ${e.toString()}',
      };
    }
  }

  /// Delete uploaded video
  static Future<Map<String, dynamic>> deleteVideo({
    required String videoId,
    required String? token,
  }) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/videos/$videoId'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'Video deleted successfully',
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to delete video',
        };
      }
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Error deleting video: ${e.toString()}',
      };
    }
  }
}
