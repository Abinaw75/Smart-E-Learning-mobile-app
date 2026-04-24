import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/study_material_service.dart';

class UploadStudyMaterialScreen extends StatefulWidget {
  const UploadStudyMaterialScreen({super.key});

  @override
  State<UploadStudyMaterialScreen> createState() =>
      _UploadStudyMaterialScreenState();
}

class _UploadStudyMaterialScreenState
    extends State<UploadStudyMaterialScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _departmentController;
  late TextEditingController _urlController;

  bool _isUploading = false;

  final List<String> _departments = [
    'CSE',
    'IT',
    'AIDS',
    'EEE',
    'ECE',
    'MECH',
    'CIVIL',
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _departmentController = TextEditingController();
    _urlController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _departmentController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  // ✅ Validate Google Drive URL
  bool _isValidGoogleDriveUrl(String url) =>
      url.contains('drive.google.com') || url.contains('docs.google.com');

  // ✅ Extract file type from URL
  String _getFileTypeFromUrl(String url) {
    if (url.contains('.pdf')) {
      return 'PDF';
    }
    if (url.contains('.doc')) {
      return 'DOC';
    }
    if (url.contains('.docx')) {
      return 'DOCX';
    }
    if (url.contains('.ppt')) {
      return 'PPT';
    }
    if (url.contains('.pptx')) {
      return 'PPTX';
    }
    if (url.contains('.xls')) {
      return 'XLS';
    }
    if (url.contains('.xlsx')) {
      return 'XLSX';
    }
    return 'LINK';
  }

  Future<void> _handleUploadMaterial() async {
    // ✅ Check authentication first
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      _showSnackBar('Please login first to upload materials', Colors.red);
      return;
    }
    debugPrint('🔐 User authenticated: ${currentUser.email}');

    // Validation
    if (_titleController.text.isEmpty) {
      _showSnackBar('Please enter material title', Colors.orange);
      return;
    }
    if (_descriptionController.text.isEmpty) {
      _showSnackBar('Please enter material description', Colors.orange);
      return;
    }
    if (_departmentController.text.isEmpty) {
      _showSnackBar('Please select a department', Colors.orange);
      return;
    }
    if (_urlController.text.isEmpty) {
      _showSnackBar('Please provide a PDF/Document link', Colors.orange);
      return;
    }

    final url = _urlController.text.trim();

    // ✅ Validate URL format
    if (!_isValidGoogleDriveUrl(url)) {
      _showSnackBar(
        '❌ Invalid link!\n\n'
        '✅ Use Google Drive or Google Docs links:\n'
        '• Google Drive: https://drive.google.com/...\n'
        '• Google Docs: https://docs.google.com/...',
        Colors.red,
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      debugPrint('📤 Saving material to Firestore...');
      debugPrint('📍 Department: ${_departmentController.text}');
      debugPrint('📄 Title: ${_titleController.text}');
      debugPrint('🔗 URL: $url');

      final fileType = _getFileTypeFromUrl(url);

      await StudyMaterialService.createStudyMaterial(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        department: _departmentController.text.trim(),
        fileType: fileType,
        fileName: _titleController.text.trim(),
        fileSize: 0, // Not applicable for links
        fileUrl: url,
        storagePath: '', // Not applicable for links
        storageBucket: '', // Not applicable for links
      );

      debugPrint('✅ Material saved to Firestore successfully!');

      if (mounted) {
        setState(() => _isUploading = false);
        _showSnackBar('✓ Material uploaded successfully!', Colors.green);

        // Clear form
        _titleController.clear();
        _descriptionController.clear();
        _departmentController.clear();
        _urlController.clear();

        Navigator.pop(context);
      }
    } on Exception catch (e) {
      if (mounted) {
        setState(() => _isUploading = false);

        var errorMsg = 'Error saving material: $e';

        if (e is FirebaseException) {
          debugPrint('🔥 Firebase Exception: ${e.code}');
          debugPrint('🔥 Message: ${e.message}');

          switch (e.code) {
            case 'permission-denied':
              errorMsg = '❌ Permission denied.\n\n'
                  'Check Firestore rules allow writes.';
              break;
            case 'unauthenticated':
              errorMsg = '❌ Please login first.';
              break;
            default:
              errorMsg = 'Firebase error: ${e.code}';
          }
        } else {
          debugPrint('❌ Exception: $e');
        }

        _showSnackBar(errorMsg, Colors.red);
      }
    }
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Upload Study Material'),
          elevation: 0,
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Upload Study Material',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Share PDF, Word, PowerPoint files with students',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              const SizedBox(height: 30),

              // ── Title ──────────────────────────────────────
              TextFormField(
                controller: _titleController,
                enabled: !_isUploading,
                decoration: InputDecoration(
                  labelText: 'Material Title',
                  hintText: 'e.g., Database Design Basics',
                  prefixIcon: const Icon(Icons.title),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Description ────────────────────────────────
              TextFormField(
                controller: _descriptionController,
                enabled: !_isUploading,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Description',
                  hintText: 'Describe the material content',
                  prefixIcon: const Icon(Icons.description_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Department Dropdown
              DropdownButtonFormField<String>(
                items: _departments
                    .map((dept) => DropdownMenuItem(
                          value: dept,
                          child: Text(dept),
                        ))
                    .toList(),
                onChanged: _isUploading
                    ? null
                    : (value) =>
                        setState(() => _departmentController.text = value ?? ''),
                decoration: InputDecoration(
                  labelText: 'Select Department',
                  prefixIcon: const Icon(Icons.business_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── PDF/Document Link ──────────────────────────
              TextFormField(
                controller: _urlController,
                enabled: !_isUploading,
                decoration: InputDecoration(
                  labelText: 'Study Material PDF Link',
                  hintText: 'https://drive.google.com/uc?export=download&id=... or https://docs.google.com/...',
                  prefixIcon: const Icon(Icons.link),
                  helperText: 'Paste Google Drive or Google Docs link',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: 3,
              ),

              const SizedBox(height: 12),

              // ── Link Preview ────────────────────────────────
              if (_urlController.text.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.link,
                            color: Colors.blue[700],
                            size: 32,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Link Added',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _getFileTypeFromUrl(_urlController.text),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.red),
                            onPressed: () {
                              _urlController.clear();
                              setState(() {});
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: _isUploading
                            ? null
                            : () async {
                                final url = _urlController.text.trim();
                                if (await canLaunchUrl(Uri.parse(url))) {
                                  await launchUrl(Uri.parse(url));
                                }
                              },
                        icon: const Icon(Icons.open_in_new),
                        label: const Text('Preview Link'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              const SizedBox(height: 20),

              // ── Saving Indicator ────────────────────────────
              if (_isUploading) ...[
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Saving to Firestore...',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),
              ],

              // ── Upload Button ──────────────────────────────
              ElevatedButton.icon(
                onPressed: _isUploading ? null : _handleUploadMaterial,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  backgroundColor: Colors.blue,
                  disabledBackgroundColor: Colors.grey[400],
                ),
                icon: _isUploading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.cloud_upload, color: Colors.white),
                label: Text(
                  _isUploading ? 'Uploading...' : 'Upload Material',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // ── Cancel Button ──────────────────────────────
              if (!_isUploading)
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Cancel'),
                ),
            ],
          ),
        ),
      );
}
