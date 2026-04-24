import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CreateCourseSessionScreen extends StatefulWidget {
  const CreateCourseSessionScreen({
    super.key,
    this.authToken,
  });
  final String? authToken;

  @override
  State<CreateCourseSessionScreen> createState() =>
      _CreateCourseSessionScreenState();
}

class _CreateCourseSessionScreenState extends State<CreateCourseSessionScreen> {
  late TextEditingController _sessionNameController;
  late TextEditingController _descriptionController;
  late TextEditingController _videoTitleController;
  late TextEditingController _videoUrlController;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isUploading = false;
  String _selectedDepartment = 'CSE';
  List<Map<String, String>> _videos = [];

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
    _sessionNameController = TextEditingController();
    _descriptionController = TextEditingController();
    _videoTitleController = TextEditingController();
    _videoUrlController = TextEditingController();
  }

  @override
  void dispose() {
    _sessionNameController.dispose();
    _descriptionController.dispose();
    _videoTitleController.dispose();
    _videoUrlController.dispose();
    super.dispose();
  }



  Future<void> _createSession() async {
    // Validation
    if (_sessionNameController.text.isEmpty) {
      _showSnackBar('Please enter session name', Colors.orange);
      return;
    }

    if (_descriptionController.text.isEmpty) {
      _showSnackBar('Please enter description', Colors.orange);
      return;
    }

    if (_videos.isEmpty) {
      _showSnackBar('Please add at least one video', Colors.orange);
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      // Create session document in Firestore
      await _firestore.collection('course_sessions').add({
        'name': _sessionNameController.text,
        'description': _descriptionController.text,
        'department': _selectedDepartment,
        'videos': _videos,
        'videoCount': _videos.length,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isActive': true,
      });

      if (mounted) {
        setState(() {
          _isUploading = false;
        });

        _showSnackBar(
          '✓ Session "${_sessionNameController.text}" with '
          '${_videos.length} videos created successfully!',
          Colors.green,
        );

        // Clear form
        _sessionNameController.clear();
        _descriptionController.clear();
        _videos = [];

        // Navigate back
        Navigator.pop(context, true);
      }
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
        _showSnackBar('Error creating session: $e', Colors.red);
      }
    }
  }

  void _addVideo() {
    if (_videoTitleController.text.isEmpty) {
      _showSnackBar('Please enter video title', Colors.orange);
      return;
    }

    if (_videoUrlController.text.isEmpty) {
      _showSnackBar('Please enter video URL', Colors.orange);
      return;
    }

    // Basic URL validation
    if (!_videoUrlController.text.startsWith('http://') && 
        !_videoUrlController.text.startsWith('https://')) {
      _showSnackBar('Please enter a valid URL starting with http:// or https://', Colors.orange);
      return;
    }

    setState(() {
      _videos.add({
        'title': _videoTitleController.text,
        'url': _videoUrlController.text,
      });
      _videoTitleController.clear();
      _videoUrlController.clear();
    });

    _showSnackBar('✓ Video added successfully', Colors.green);
  }

  void _removeVideo(int index) {
    setState(() {
      _videos.removeAt(index);
    });
    _showSnackBar('✓ Video removed', Colors.orange);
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
        title: const Text('Create Course Session'),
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
              'Create Course Session',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create a course session with multiple videos',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 30),

            // ============ SESSION DETAILS ============
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[900] : Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Session Details',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Session Name
                  TextFormField(
                    controller: _sessionNameController,
                    enabled: !_isUploading,
                    decoration: InputDecoration(
                      labelText: 'Session Name *',
                      hintText: 'e.g., Python Programming',
                      prefixIcon: const Icon(Icons.bookmark),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Description
                  TextFormField(
                    controller: _descriptionController,
                    enabled: !_isUploading,
                    maxLines: 3,
                    maxLength: 300,
                    decoration: InputDecoration(
                      labelText: 'Description *',
                      hintText:
                          'Detailed description of this session',
                      prefixIcon: const Icon(Icons.description),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Department Dropdown (Where section will show)
                  DropdownButtonFormField<String>(
                    initialValue: _selectedDepartment,
                    onChanged: _isUploading
                        ? null
                        : (newValue) {
                            setState(() {
                              _selectedDepartment =
                                  newValue ?? 'CSE';
                            });
                          },
                    decoration: InputDecoration(
                      labelText: 'Department (Where section will show) *',
                      prefixIcon: const Icon(Icons.domain),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                    ),
                    items: _departments
                        .map((dept) => DropdownMenuItem(
                              value: dept,
                              child: Text(dept),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // ============ ADD VIDEOS ============
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[900] : Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add Videos to Session',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Video Title Input
                  TextFormField(
                    controller: _videoTitleController,
                    enabled: !_isUploading,
                    decoration: InputDecoration(
                      labelText: 'Video Title',
                      hintText: 'e.g., Introduction to Python',
                      prefixIcon: const Icon(Icons.video_library),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Video URL Input
                  TextFormField(
                    controller: _videoUrlController,
                    enabled: !_isUploading,
                    decoration: InputDecoration(
                      labelText: 'Video URL',
                      hintText: 'https://youtube.com/watch?v=...',
                      prefixIcon: const Icon(Icons.link),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Add Video Button
                  ElevatedButton.icon(
                    onPressed: _isUploading ? null : _addVideo,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: Colors.blue,
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Video'),
                  ),

                  // Videos List
                  if (_videos.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      'Videos (${_videos.length})',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _videos.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final video = _videos[index];
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.grey[800] : Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isDark ? Colors.grey[700]! : Colors.grey[200]!,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.video_library,
                                  size: 20,
                                  color: Colors.blue,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      video['title'] ?? '',
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      video['url'] ?? '',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey[600],
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () => _removeVideo(index),
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: Colors.red[400],
                                  size: 18,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ] else ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[800] : Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.blue[400],
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Add at least one video to create the session',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue[400],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 30),

            // ============ CREATE BUTTON ============
            ElevatedButton.icon(
              onPressed: _isUploading ? null : _createSession,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.green,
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
                  : const Icon(Icons.check_circle),
              label: Text(
                _isUploading
                    ? 'Creating...'
                    : 'Create Session',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
