import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/video_service.dart';
import '../../theme/app_theme.dart';

class VideoUploadScreen extends StatefulWidget {
  const VideoUploadScreen({
    super.key,
    this.authToken,
  });
  final String? authToken;

  @override
  State<VideoUploadScreen> createState() => _VideoUploadScreenState();
}

class _VideoUploadScreenState extends State<VideoUploadScreen> {
  late TextEditingController _titleController;
  late TextEditingController _videoUrlController;
  late TextEditingController _durationController;
  late TextEditingController _descriptionController;

  bool _isValidating = false;
  bool _isUploading = false;
  String? _detectedPlatform;
  String? _validationMessage;
  bool _isUrlValid = false;
  String _selectedDepartment = 'CSE';

  final List<String> _departments = [
    'CSE',
    'IT',
    'AIDS',
    'EEE',
    'ECE',
    'MECH',
    'CIVIL'
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _videoUrlController = TextEditingController();
    _durationController = TextEditingController();
    _descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _videoUrlController.dispose();
    _durationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _validateVideoUrl() async {
    if (_videoUrlController.text.isEmpty) {
      _showSnackBar('Please enter a video URL', Colors.orange);
      return;
    }

    setState(() {
      _isValidating = true;
      _validationMessage = 'Validating URL...';
    });

    final result =
        await VideoService.validateVideoUrl(_videoUrlController.text);

    if (!mounted) {
      return;
    }

    setState(() {
      _isValidating = false;
      _isUrlValid = result['isValid'] as bool;
      _detectedPlatform = result['platform'] as String?;
      _validationMessage = result['message'] as String?;
    });

    if (_isUrlValid) {
      _showSnackBar('✓ Video URL is valid', Colors.green);
    } else {
      _showSnackBar('✗ ${_validationMessage ?? "Invalid URL"}', Colors.red);
    }
  }

  Future<void> _handleUploadVideo() async {
    // Validation
    if (_titleController.text.isEmpty) {
      _showSnackBar('Please enter a lesson title', Colors.orange);
      return;
    }

    if (_videoUrlController.text.isEmpty) {
      _showSnackBar('Please enter a video URL', Colors.orange);
      return;
    }

    if (!_isUrlValid) {
      _showSnackBar('Please validate the video URL first', Colors.orange);
      return;
    }

    if (_durationController.text.isEmpty) {
      _showSnackBar('Please enter video duration', Colors.orange);
      return;
    }

    final duration = int.tryParse(_durationController.text);
    if (duration == null || duration <= 0) {
      _showSnackBar(
          'Please enter a valid duration (must be > 0)', Colors.orange);
      return;
    }

    setState(() {
      _isUploading = true;
    });

    final result = await VideoService.uploadVideoUrl(
      title: _titleController.text,
      videoUrl: _videoUrlController.text,
      durationMinutes: duration,
      description: _descriptionController.text,
      department: _selectedDepartment,
      token: widget.authToken,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _isUploading = false;
    });

    if (result['success'] == true) {
      _showSnackBar(
        '✓ Video uploaded successfully!',
        Colors.green,
      );

      // Clear form
      _titleController.clear();
      _videoUrlController.clear();
      _durationController.clear();
      _descriptionController.clear();
      _isUrlValid = false;
      _detectedPlatform = null;
      _validationMessage = null;

      // Navigate back
      if (mounted) {
        Navigator.pop(context, true);
      }
    } else {
      _showSnackBar(
        '✗ ${result['message'] ?? "Failed to upload video"}',
        Colors.red,
      );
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

  Widget _buildUrlValidationStatus() {
    if (_videoUrlController.text.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _isUrlValid
            ? Colors.green.withValues(alpha: 0.1)
            : Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _isUrlValid ? Colors.green : Colors.orange,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            _isUrlValid ? Icons.check_circle : Icons.info,
            color: _isUrlValid ? Colors.green : Colors.orange,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_detectedPlatform != null)
                  Text(
                    'Platform: $_detectedPlatform',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: _isUrlValid ? Colors.green : Colors.orange,
                    ),
                  ),
                if (_validationMessage != null)
                  Text(
                    _validationMessage!,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: _isUrlValid ? Colors.green : Colors.orange,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Video'),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Text(
              'Upload Video by URL',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Share video content from YouTube, Vimeo, '
              'or any streaming platform',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 30),

            // Video URL Field
            TextFormField(
              controller: _videoUrlController,
              enabled: !_isUploading,
              decoration: InputDecoration(
                labelText: 'Video URL *',
                hintText:
                    'https://youtube.com/watch?v=... or https://vimeo.com/123456',
                prefixIcon: const Icon(Icons.link),
                suffixIcon: _isValidating
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              ),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 12),

            // Validate URL Button
            ElevatedButton.icon(
              onPressed:
                  _isValidating || _isUploading ? null : _validateVideoUrl,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.verified),
              label: Text(
                _isValidating ? 'Validating...' : 'Verify URL',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 12),

            // Validation Status
            _buildUrlValidationStatus(),
            const SizedBox(height: 24),

            // Title Field
            TextFormField(
              controller: _titleController,
              enabled: !_isUploading,
              decoration: InputDecoration(
                labelText: 'Lesson Title *',
                hintText: 'Enter lesson title',
                prefixIcon: const Icon(Icons.video_library),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              ),
            ),
            const SizedBox(height: 20),

            // Description Field
            TextFormField(
              controller: _descriptionController,
              enabled: !_isUploading,
              maxLines: 3,
              maxLength: 500,
              decoration: InputDecoration(
                labelText: 'Description',
                hintText: 'Brief description of the video content',
                prefixIcon: const Icon(Icons.description),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              ),
            ),
            const SizedBox(height: 20),

            // Duration Field
            TextFormField(
              controller: _durationController,
              enabled: !_isUploading,
              decoration: InputDecoration(
                labelText: 'Duration (minutes) *',
                hintText: 'e.g., 45',
                prefixIcon: const Icon(Icons.schedule),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),

            // Department Field
            DropdownButtonFormField<String>(
              initialValue: _selectedDepartment,
              decoration: InputDecoration(
                labelText: 'Department *',
                hintText: 'Select department',
                prefixIcon: const Icon(Icons.school),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              ),
              items: _departments
                  .map((dept) => DropdownMenuItem<String>(
                        value: dept,
                        child: Text(dept),
                      ))
                  .toList(),
              onChanged: !_isUploading
                  ? (value) {
                      if (value != null) {
                        setState(() {
                          _selectedDepartment = value;
                        });
                      }
                    }
                  : null,
            ),
            const SizedBox(height: 30),

            // Upload Button
            ElevatedButton.icon(
              onPressed:
                  _isUploading || _isValidating ? null : _handleUploadVideo,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppTheme.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: _isUploading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.cloud_upload),
              label: Text(
                _isUploading ? 'Uploading...' : 'Upload Video',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Support Information
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.primaryColor.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Supported Platforms',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• YouTube (youtube.com, youtu.be)\n'
                    '• Vimeo (vimeo.com)\n'
                    '• Dailymotion (dailymotion.com)\n'
                    '• Direct video links (.mp4, .webm, etc.)',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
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
}
