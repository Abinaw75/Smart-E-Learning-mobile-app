import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/video_service.dart';
import '../../theme/app_theme.dart';

class ManageVideosScreen extends StatefulWidget {
  const ManageVideosScreen({
    super.key,
    this.authToken,
  });

  final String? authToken;

  @override
  State<ManageVideosScreen> createState() => _ManageVideosScreenState();
}

class _ManageVideosScreenState extends State<ManageVideosScreen> {
  late FirebaseFirestore _firestore;
  bool _isLoading = true;
  List<Map<String, dynamic>> _videos = [];
  String _filterStatus = 'All';

  @override
  void initState() {
    super.initState();
    _firestore = FirebaseFirestore.instance;
    _loadVideos();
  }

  Future<void> _loadVideos() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Get all course sessions
      final sessionsSnapshot =
          await _firestore.collection('course_sessions').get();

      final allVideos = <Map<String, dynamic>>[];

      // Extract videos from each course session
      for (final sessionDoc in sessionsSnapshot.docs) {
        final sessionData = sessionDoc.data();
        final videos = sessionData['videos'] as List<dynamic>?;

        if (videos != null) {
          for (var i = 0; i < videos.length; i++) {
            final video = videos[i] as Map<String, dynamic>;
            allVideos.add({
              'id': '${sessionDoc.id}_$i', // Unique ID for each video
              'sessionId': sessionDoc.id,
              'videoIndex': i,
              'sessionTitle': sessionData['title'] ?? 'Untitled Session',
              ...video,
            });
          }
        }
      }

      // Also check regular courses collection as fallback
      final coursesSnapshot = await _firestore.collection('courses').get();
      for (final courseDoc in coursesSnapshot.docs) {
        final courseData = courseDoc.data();
        if (courseData['youtubeUrl'] != null) {
          allVideos.add({
            'id': courseDoc.id,
            'title': courseData['title'] ?? 'Untitled',
            'youtubeUrl': courseData['youtubeUrl'],
            'duration': courseData['duration'] ?? 0,
            'description': courseData['description'] ?? '',
            'platform': courseData['platform'] ?? 'Unknown',
            'status': courseData['status'] ?? 'Approved',
            'createdAt': courseData['createdAt'],
            'isCourseVideo': true,
          });
        }
      }

      if (mounted) {
        setState(() {
          _videos = allVideos;
          _isLoading = false;
        });
      }
    } on Exception catch (e) {
      debugPrint('Error loading videos: $e');
      if (mounted) {
        _showSnackBar('Failed to load videos: $e', Colors.red);
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _deleteVideo(String videoId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Video'),
        content: const Text(
          'Are you sure you want to delete this video? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) {
      return;
    }

    try {
      final video = _videos.firstWhere(
        (v) => v['id'] == videoId,
        orElse: () => {},
      );

      if (video.isEmpty) {
        _showSnackBar('Video not found', Colors.red);
        return;
      }

      // If it's a nested video in course_sessions
      if (video.containsKey('sessionId') && video.containsKey('videoIndex')) {
        final sessionId = video['sessionId'] as String;
        final videoIndex = video['videoIndex'] as int;

        final sessionDoc =
            await _firestore.collection('course_sessions').doc(sessionId).get();

        if (sessionDoc.exists) {
          final videos = List<Map<String, dynamic>>.from(
            sessionDoc['videos'] ?? [],
          );

          if (videoIndex >= 0 && videoIndex < videos.length) {
            videos.removeAt(videoIndex);

            await _firestore
                .collection('course_sessions')
                .doc(sessionId)
                .update({
              'videos': videos,
              'videoCount': videos.length,
            });

            _showSnackBar('✓ Video deleted successfully', Colors.green);
            await _loadVideos();
          }
        }
      } else if (video['isCourseVideo'] == true) {
        // If it's a direct course video
        await _firestore.collection('courses').doc(video['id']).delete();
        _showSnackBar('✓ Video deleted successfully', Colors.green);
        await _loadVideos();
      }
    } on Exception catch (e) {
      _showSnackBar('Failed to delete video: $e', Colors.red);
    }
  }

  void _editVideo(Map<String, dynamic> video) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditVideoScreen(
          video: video,
          authToken: widget.authToken,
        ),
      ),
    ).then((result) {
      if (result == true) {
        _loadVideos();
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

  List<Map<String, dynamic>> get _filteredVideos {
    if (_filterStatus == 'All') {
      return _videos;
    }
    return _videos.where((video) => video['status'] == _filterStatus).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Videos'),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadVideos,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _videos.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.video_library_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No videos uploaded yet',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // Filter Tabs
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          _buildFilterChip('All'),
                          const SizedBox(width: 8),
                          _buildFilterChip('Approved'),
                          const SizedBox(width: 8),
                          _buildFilterChip('Pending'),
                        ],
                      ),
                    ),
                    // Video List
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        itemCount: _filteredVideos.length,
                        itemBuilder: (context, index) {
                          final video = _filteredVideos[index];
                          return _buildVideoCard(video, isDark);
                        },
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _filterStatus == label;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _filterStatus = label;
        });
      },
      backgroundColor: isSelected ? AppTheme.primaryColor : Colors.transparent,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.grey[700],
        fontWeight: FontWeight.w500,
      ),
      side: BorderSide(
        color: isSelected ? AppTheme.primaryColor : Colors.grey[300]!,
      ),
    );
  }

  Widget _buildVideoCard(Map<String, dynamic> video, bool isDark) {
    final title = video['title'] ?? 'Untitled';
    final platform = video['platform'] ?? 'Unknown';
    final duration = video['duration'] ?? 0;
    final status = video['status'] ?? 'Approved';
    final createdAt = (video['createdAt'] as Timestamp?)?.toDate();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
          child: const Icon(
            Icons.video_library,
            color: AppTheme.primaryColor,
          ),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.play_circle_outline,
                    size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  platform,
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.schedule, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  '${duration}m',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: status == 'Approved'
                        ? Colors.green.withValues(alpha: 0.1)
                        : Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color:
                          status == 'Approved' ? Colors.green : Colors.orange,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (createdAt != null)
                  Text(
                    _formatDate(createdAt),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              _editVideo(video);
            } else if (value == 'delete') {
              _deleteVideo(video['id']);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 18, color: Colors.blue),
                  SizedBox(width: 12),
                  Text('Edit'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 18, color: Colors.red),
                  SizedBox(width: 12),
                  Text('Delete'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      return 'Today';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

// Edit Video Screen
class EditVideoScreen extends StatefulWidget {
  const EditVideoScreen({
    required this.video,
    this.authToken,
    super.key,
  });

  final Map<String, dynamic> video;
  final String? authToken;

  @override
  State<EditVideoScreen> createState() => _EditVideoScreenState();
}

class _EditVideoScreenState extends State<EditVideoScreen> {
  late TextEditingController _titleController;
  late TextEditingController _videoUrlController;
  late TextEditingController _durationController;
  late TextEditingController _descriptionController;

  bool _isSaving = false;
  bool _isValidating = false;
  bool _isUrlValid = false;
  String? _detectedPlatform;
  String? _validationMessage;
  late FirebaseFirestore _firestore;

  @override
  void initState() {
    super.initState();
    _firestore = FirebaseFirestore.instance;

    _titleController = TextEditingController(text: widget.video['title'] ?? '');
    _videoUrlController =
        TextEditingController(text: widget.video['youtubeUrl'] ?? '');
    _durationController = TextEditingController(
      text: (widget.video['duration'] ?? 0).toString(),
    );
    _descriptionController =
        TextEditingController(text: widget.video['description'] ?? '');

    // Mark URL as initially valid if it exists
    if (_videoUrlController.text.isNotEmpty) {
      _isUrlValid = true;
    }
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

  Future<void> _saveChanges() async {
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
        'Please enter a valid duration (must be > 0)',
        Colors.orange,
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await _firestore.collection('courses').doc(widget.video['id']).update({
        'title': _titleController.text,
        'youtubeUrl': _videoUrlController.text,
        'duration': duration,
        'description': _descriptionController.text,
        'platform': _detectedPlatform ?? 'Unknown',
        'updatedAt': DateTime.now(),
      });

      if (mounted) {
        _showSnackBar('✓ Video updated successfully!', Colors.green);
        Navigator.pop(context, true);
      }
    } on Exception catch (e) {
      if (mounted) {
        _showSnackBar('Failed to update video: $e', Colors.red);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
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
            child: Text(
              _validationMessage ?? '',
              style: TextStyle(
                fontSize: 12,
                color: _isUrlValid ? Colors.green : Colors.orange,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Edit Video'),
          elevation: 0,
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Edit Video Details',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // Title Field
              TextFormField(
                controller: _titleController,
                enabled: !_isSaving,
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
                enabled: !_isSaving,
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

              // Video URL Field
              TextFormField(
                controller: _videoUrlController,
                enabled: !_isSaving,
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
                    _isValidating || _isSaving ? null : _validateVideoUrl,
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

              // Duration Field
              TextFormField(
                controller: _durationController,
                enabled: !_isSaving,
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
              const SizedBox(height: 30),

              // Save Button
              ElevatedButton.icon(
                onPressed: _isSaving || _isValidating ? null : _saveChanges,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppTheme.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.save),
                label: Text(
                  _isSaving ? 'Saving...' : 'Save Changes',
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
