import 'package:flutter/material.dart';

class Course {
  Course({
    required this.id,
    required this.title,
    required this.description,
    required this.youtubeUrl,
    required this.instructor,
    required this.department,
    required this.rating,
    required this.ratingCount,
    required this.status,
    required this.views,
    required this.enrollments,
    required this.createdBy,
    required this.createdAt,
  });

  /// Parse Course from JSON (MongoDB response or Firestore)
  factory Course.fromJson(Map<String, dynamic> json) {
    DateTime parseTimestamp(dynamic timestamp) {
      if (timestamp == null) {
        return DateTime.now();
      }

      // If it's already a DateTime, return it
      if (timestamp is DateTime) {
        return timestamp;
      }

      // If it's a Firestore Timestamp string representation
      final timestampStr = timestamp.toString();

      // Handle Firestore Timestamp format:
      // "Timestamp(seconds=..., nanoseconds=...)"
      if (timestampStr.contains('Timestamp')) {
        try {
          final match = RegExp(r'seconds=(\d+)').firstMatch(timestampStr);
          if (match != null) {
            final seconds = int.parse(match.group(1)!);
            return DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
          }
        } on Exception catch (e) {
          debugPrint('Error parsing Firestore timestamp: $e');
          return DateTime.now();
        }
      }

      // Try standard ISO format parsing
      try {
        return DateTime.parse(timestampStr);
      } on Exception catch (e) {
        debugPrint('Error parsing timestamp: $e');
        return DateTime.now();
      }
    }

    return Course(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      title: json['title'] ?? json['name'] ?? '',
      description: json['description'] ?? '',
      youtubeUrl: json['youtubeUrl'] ?? json['videoUrl'] ?? '',
      instructor: json['instructor'] ?? '',
      department: json['department'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      ratingCount: json['ratingCount'] ?? 0,
      status: json['status'] ?? 'Pending',
      views: json['views'] ?? 0,
      enrollments: json['enrollments'] ?? 0,
      createdBy: json['createdBy'] ?? '',
      createdAt: parseTimestamp(json['createdAt']),
    );
  }
  final String id;
  final String title;
  final String description;
  final String youtubeUrl;
  final String instructor;
  final String department;
  final double rating;
  final int ratingCount;
  final String status;
  final int views;
  final int enrollments;
  final String createdBy;
  final DateTime createdAt;

  /// Convert to JSON for API requests
  Map<String, dynamic> toJson() => {
        '_id': id,
        'title': title,
        'description': description,
        'youtubeUrl': youtubeUrl,
        'instructor': instructor,
        'department': department,
        'rating': rating,
        'ratingCount': ratingCount,
        'status': status,
        'views': views,
        'enrollments': enrollments,
        'createdBy': createdBy,
        'createdAt': createdAt.toIso8601String(),
      };

  /// Extract YouTube video ID from URL
  String? getYoutubeVideoId() {
    if (youtubeUrl.isEmpty) {
      return null;
    }

    try {
      if (youtubeUrl.contains('youtube.com')) {
        final uri = Uri.parse(youtubeUrl);
        return uri.queryParameters['v'];
      } else if (youtubeUrl.contains('youtu.be')) {
        // Format: https://youtu.be/VIDEO_ID or https://youtu.be/VIDEO_ID?si=...
        final uri = Uri.parse(youtubeUrl);
        final pathSegments = uri.path.split('/');
        // Path is like: /VIDEO_ID
        if (pathSegments.length >= 2) {
          return pathSegments[1]; // Get VIDEO_ID without query params
        }
        return null;
      }
    } on Exception {
      return null;
    }
    return null;
  }

  /// Generate YouTube thumbnail URL
  String? getThumbnailUrl() {
    final videoId = getYoutubeVideoId();
    if (videoId != null) {
      return 'https://img.youtube.com/vi/$videoId/hqdefault.jpg';
    }
    return null;
  }
}
