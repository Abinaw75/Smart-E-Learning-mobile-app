import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/video_service.dart';
import '../../theme/app_theme.dart';

class AddLessonScreen extends StatefulWidget {
  const AddLessonScreen({super.key});

  @override
  State<AddLessonScreen> createState() => _AddLessonScreenState();
}

class _AddLessonScreenState extends State<AddLessonScreen> {
  late TextEditingController _titleController;
  late TextEditingController _videoUrlController;
  late TextEditingController _durationController;
  late TextEditingController _descriptionController;

  bool _isValidating = false;
  bool _isCreating = false;
  String? _detectedPlatform;
  bool _isUrlValid = false;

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
    });

    final result =
        await VideoService.validateVideoUrl(_videoUrlController.text);

    setState(() {
      _isValidating = false;
      _isUrlValid = result['isValid'] as bool;
      _detectedPlatform = result['platform'] as String?;
    });

    if (_isUrlValid) {
      _showSnackBar('✓ Video URL is valid', Colors.green);
    } else {
      _showSnackBar('✗ Invalid video URL', Colors.red);
    }
  }

  void _handleAddLesson() {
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
      _showSnackBar('Please enter a valid duration', Colors.orange);
      return;
    }

    setState(() {
      _isCreating = true;
    });

    // Simulate API call
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isCreating = false;
        });

        _showSnackBar('✓ Lesson created successfully!', Colors.green);

        // Clear form
        _titleController.clear();
        _videoUrlController.clear();
        _durationController.clear();
        _descriptionController.clear();
        _isUrlValid = false;
        _detectedPlatform = null;
      }
    });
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
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Lesson'),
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
              'Create New Lesson',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add a new lesson by providing video URL and details',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 30),

            // Lesson Title
            TextFormField(
              controller: _titleController,
              enabled: !_isCreating,
              decoration: InputDecoration(
                labelText: 'Lesson Title *',
                hintText: 'Enter lesson title',
                prefixIcon: const Icon(Icons.video_library_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Video URL
            TextFormField(
              controller: _videoUrlController,
              enabled: !_isCreating,
              decoration: InputDecoration(
                labelText: 'Video URL *',
                hintText: 'https://youtube.com/watch?v=...',
                prefixIcon: const Icon(Icons.link_outlined),
                suffixIcon: _isValidating
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : (_isUrlValid
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : null),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 12),

            // Validate URL Button
            if (!_isUrlValid)
              ElevatedButton.icon(
                onPressed:
                    _isValidating || _isCreating ? null : _validateVideoUrl,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: const Icon(Icons.verified),
                label: Text(
                  _isValidating ? 'Validating...' : 'Verify URL',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),

            // Platform Display
            if (_detectedPlatform != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle,
                          color: Colors.green, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Platform: $_detectedPlatform',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 20),

            // Description
            TextFormField(
              controller: _descriptionController,
              enabled: !_isCreating,
              maxLines: 3,
              maxLength: 500,
              decoration: InputDecoration(
                labelText: 'Description',
                hintText: 'Brief description of the lesson content',
                prefixIcon: const Icon(Icons.description_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Duration
            TextFormField(
              controller: _durationController,
              enabled: !_isCreating,
              decoration: InputDecoration(
                labelText: 'Duration (minutes) *',
                hintText: 'Enter duration in minutes',
                prefixIcon: const Icon(Icons.schedule_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 30),

            // Create Lesson Button
            ElevatedButton.icon(
              onPressed: _isCreating || _isValidating ? null : _handleAddLesson,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppTheme.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: _isCreating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.add),
              label: Text(
                _isCreating ? 'Creating...' : 'Create Lesson',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
