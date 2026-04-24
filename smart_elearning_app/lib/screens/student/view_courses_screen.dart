import 'package:flutter/material.dart';
// import '../../models/course_model.dart'; // Currently unused
import '../../services/course_session_service.dart';

class ViewCoursesScreen extends StatefulWidget {
  const ViewCoursesScreen({super.key});

  @override
  State<ViewCoursesScreen> createState() => _ViewCoursesScreenState();
}

class _ViewCoursesScreenState extends State<ViewCoursesScreen> {
  late Future<List<Map<String, dynamic>>> _sessionsFuture;

  @override
  void initState() {
    super.initState();
    _sessionsFuture = CourseSessionService.getAllSessions();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('View Courses'),
          backgroundColor: const Color(0xFFD4AF37),
          elevation: 0,
        ),
        body: FutureBuilder<List<Map<String, dynamic>>>(
          future: _sessionsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFD4AF37)),
                ),
              );
            }

            if (snapshot.hasError) {
              return _buildErrorWidget(snapshot.error.toString(), context);
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return _buildErrorWidget(
                'No sessions available',
                context,
              );
            }

            final sessions = snapshot.data!;

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sessions.length,
              itemBuilder: (context, index) {
                final session = sessions[index];
                return _SessionCard(session: session);
              },
            );
          },
        ),
      );

  Widget _buildErrorWidget(String error, BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 60,
                color: Colors.red[400],
              ),
              const SizedBox(height: 16),
              Text(
                'Error Loading Courses',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                error.replaceFirst('Exception: ', ''),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _sessionsFuture = CourseSessionService.getAllSessions();
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.session});

  final Map<String, dynamic> session;

  int _getVideoCount() {
    // New format: videos array with objects
    if (session['videos'] != null) {
      final videos = session['videos'] as List;
      if (videos.isNotEmpty) {
        return videos.length;
      }
    }

    // Old format: videoUrls array
    if (session['videoUrls'] != null) {
      final videoUrls = session['videoUrls'] as List;
      if (videoUrls.isNotEmpty) {
        return videoUrls.length;
      }
    }

    // Fallback to numberOfVideos field
    return session['numberOfVideos'] ?? session['videoCount'] ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final name = session['name'] ?? 'Unknown Session';
    final department = session['department'] ?? 'N/A';
    final description = session['description'] ?? 'No description';
    final videoCount = _getVideoCount();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFD4AF37),
          child: Icon(Icons.video_library, color: Colors.white),
        ),
        title: Text(
          name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Department: $department',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.video_library, size: 16, color: Colors.blue),
                const SizedBox(width: 4),
                Text(
                  '$videoCount video${videoCount != 1 ? 's' : ''}',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }
}
