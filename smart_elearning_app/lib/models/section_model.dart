import 'package:flutter/material.dart';

/// Represents a section within a course
/// Sections group related lessons together
class Section {
  Section({
    required this.id,
    required this.courseId,
    required this.title,
    required this.description,
    required this.sectionOrder,
    required this.createdAt,
    required this.lessons,
  });

  /// Create a new section for creation
  Section.createNew({
    required this.courseId,
    required this.title,
    required this.description,
    required this.sectionOrder,
  })  : id = '',
        createdAt = DateTime.now(),
        lessons = []; // Videos in this section

  /// Parse Section from JSON
  factory Section.fromJson(Map<String, dynamic> json, {List<Lesson>? lessons}) {
    DateTime parseTimestamp(dynamic timestamp) {
      if (timestamp == null) {
        return DateTime.now();
      }
      
      if (timestamp is DateTime) {
        return timestamp;
      }
      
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
      
      try {
        return DateTime.parse(timestampStr);
      } on Exception catch (e) {
        debugPrint('Error parsing timestamp: $e');
        return DateTime.now();
      }
    }

    return Section(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      courseId: json['courseId']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      sectionOrder: json['sectionOrder'] ?? 0,
      createdAt: parseTimestamp(json['createdAt']),
      lessons: lessons ?? [],
    );
  }

  final String id;
  final String courseId;
  final String title;
  final String description;
  final int sectionOrder; // Order within the course
  final DateTime createdAt;
  final List<Lesson> lessons;

  /// Convert to JSON for API requests
  Map<String, dynamic> toJson() => {
        'id': id,
        'courseId': courseId,
        'title': title,
        'description': description,
        'sectionOrder': sectionOrder,
        'createdAt': createdAt.toIso8601String(),
      };
}

/// Represents a lesson (video) within a section
class Lesson {
  Lesson({
    required this.id,
    required this.sectionId,
    required this.courseId,
    required this.title,
    required this.description,
    required this.videoUrl,
    required this.duration,
    required this.lessonOrder,
    required this.thumbnailUrl,
    required this.uploadedAt,
    required this.uploadedBy,
  });

  /// Create a new lesson for upload
  Lesson.createNew({
    required this.sectionId,
    required this.courseId,
    required this.title,
    required this.description,
    required this.videoUrl,
    required this.duration,
    required this.lessonOrder,
    required this.uploadedBy,
    this.thumbnailUrl = '',
  })  : id = '',
        uploadedAt = DateTime.now();

  /// Parse Lesson from JSON
  factory Lesson.fromJson(Map<String, dynamic> json) {
    DateTime parseTimestamp(dynamic timestamp) {
      if (timestamp == null) {
        return DateTime.now();
      }
      
      if (timestamp is DateTime) {
        return timestamp;
      }
      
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
      
      try {
        return DateTime.parse(timestampStr);
      } on Exception catch (e) {
        debugPrint('Error parsing timestamp: $e');
        return DateTime.now();
      }
    }

    return Lesson(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      sectionId: json['sectionId']?.toString() ?? '',
      courseId: json['courseId']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      videoUrl: json['videoUrl'] ?? '',
      duration: (json['duration'] as num?)?.toInt() ?? 0,
      lessonOrder: json['lessonOrder'] ?? 0,
      thumbnailUrl: json['thumbnailUrl'] ?? '',
      uploadedAt: parseTimestamp(json['uploadedAt']),
      uploadedBy: json['uploadedBy'] ?? '',
    );
  }

  final String id;
  final String sectionId;
  final String courseId;
  final String title;
  final String description;
  final String videoUrl;
  final int duration; // Duration in seconds
  final int lessonOrder; // Order within the section
  final String thumbnailUrl;
  final DateTime uploadedAt;
  final String uploadedBy;

  /// Convert to JSON for API requests
  Map<String, dynamic> toJson() => {
        'id': id,
        'sectionId': sectionId,
        'courseId': courseId,
        'title': title,
        'description': description,
        'videoUrl': videoUrl,
        'duration': duration,
        'lessonOrder': lessonOrder,
        'thumbnailUrl': thumbnailUrl,
        'uploadedAt': uploadedAt.toIso8601String(),
        'uploadedBy': uploadedBy,
      };

  /// Format duration as HH:MM:SS
  String get formattedDuration {
    final hours = duration ~/ 3600;
    final minutes = (duration % 3600) ~/ 60;
    final seconds = duration % 60;

    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}
