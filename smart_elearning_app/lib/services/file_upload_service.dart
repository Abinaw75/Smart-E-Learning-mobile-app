import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Service for saving study material links to Firestore
/// ✅ No Firebase Storage needed — uses Google Drive links instead
class FileUploadService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Save a Google Drive PDF link to Firestore
  static Future<String> uploadStudyMaterial({
    required String driveLink,
    required String courseId,
    required String fileName,
    required Function(double) onProgress,
  }) async {
    try {
      debugPrint('💾 Saving study material link: $driveLink');

      // Simulate progress for UI
      onProgress(0.5);

      // ✅ Convert Google Drive share link to direct link if needed
      final directLink = _convertToDirectLink(driveLink);

      // ✅ Save to Firestore instead of Storage
      final docRef = await _firestore
          .collection('study_materials')
          .add({
        'courseId': courseId,
        'fileName': fileName,
        'downloadUrl': directLink,
        'originalLink': driveLink,
        'fileType': getFileTypeLabel(fileName),
        'uploadedAt': FieldValue.serverTimestamp(),
      });

      onProgress(1);
      debugPrint('✅ Study material saved: ${docRef.id}');

      return directLink;
    } on FirebaseException catch (e) {
      debugPrint('❌ Firestore error: ${e.message}');
      throw Exception('Save failed: ${e.message}');
    } catch (e) {
      debugPrint('❌ Error: $e');
      throw Exception('Save failed: $e');
    }
  }

  /// Delete a study material from Firestore by its URL
  static Future<void> deleteFile(String downloadUrl) async {
    try {
      // Find and delete the Firestore document
      final query = await _firestore
          .collection('study_materials')
          .where('downloadUrl', isEqualTo: downloadUrl)
          .get();

      for (final doc in query.docs) {
        await doc.reference.delete();
      }

      debugPrint('🗑️ Study material deleted');
    } catch (e) {
      debugPrint('❌ Delete error: $e');
      throw Exception('Delete failed: $e');
    }
  }

  /// ✅ Convert Google Drive share link to direct viewable link
  static String _convertToDirectLink(String url) {
    // Handle: https://drive.google.com/file/d/FILE_ID/view?usp=sharing
    if (url.contains('drive.google.com/file/d/')) {
      final regex = RegExp(r'/file/d/([^/]+)');
      final match = regex.firstMatch(url);
      if (match != null) {
        final fileId = match.group(1);
        return 'https://drive.google.com/uc?export=download&id=$fileId';
      }
    }

    // Handle: https://drive.google.com/open?id=FILE_ID
    if (url.contains('drive.google.com/open?id=')) {
      final fileId = url.split('id=').last;
      return 'https://drive.google.com/uc?export=download&id=$fileId';
    }

    // Return as-is if already a direct link or unknown format
    return url;
  }

  /// ✅ Validate if the link is a Google Drive link
  static bool isValidDriveLink(String url) => url.contains('drive.google.com') ||
        url.contains('docs.google.com');

  /// Get file size string (kept for UI compatibility)
  static String getFileSizeString(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  /// Check if file type is allowed
  static bool isFileTypeAllowed(String fileName) {
    const allowedExtensions = [
      'pdf', 'doc', 'docx',
      'ppt', 'pptx',
      'xls', 'xlsx',
      'txt', 'zip',
    ];
    final extension = fileName.split('.').last.toLowerCase();
    return allowedExtensions.contains(extension);
  }

  /// Get file type label from file name
  static String getFileTypeLabel(String fileName) =>
      fileName.split('.').last.toUpperCase();
}
