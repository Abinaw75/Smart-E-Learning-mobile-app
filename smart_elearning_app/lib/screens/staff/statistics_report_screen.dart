import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/study_material_service.dart';

class StatisticsReportScreen extends StatefulWidget {
  const StatisticsReportScreen({super.key});

  @override
  State<StatisticsReportScreen> createState() => _StatisticsReportScreenState();
}

class _StatisticsReportScreenState extends State<StatisticsReportScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = true;

  int _totalCourses = 0;
  int _totalLessons = 0;
  int _totalStudyMaterials = 0;
  int _totalStudents = 0;
  int _totalVideoWatches = 0;
  int _totalQuizAttempts = 0;

  List<Map<String, dynamic>> _courseStats = [];
  List<Map<String, dynamic>> _recentMaterials = [];
  List<Map<String, dynamic>> _topWatchedCourses = [];

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    setState(() => _isLoading = true);
    try {
      await Future.wait([
        _loadCourseStats(),
        _loadStudyMaterialStats(),
        _loadStudentStats(),
        _loadVideoWatchStats(),
        _loadQuizStats(),
      ]);
    } on Exception catch (e) {
      debugPrint('Error loading statistics: $e');
    }
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadCourseStats() async {
    final coursesSnap = await _firestore.collection('courses').get();
    _totalCourses = coursesSnap.size;

    var lessonCount = 0;
    final courseList = <Map<String, dynamic>>[];

    for (final courseDoc in coursesSnap.docs) {
      final courseData = courseDoc.data();
      final lessonsSnap = await _firestore
          .collection('courses')
          .doc(courseDoc.id)
          .collection('lessons')
          .get();
      final count = lessonsSnap.size;
      lessonCount += count;

      courseList.add({
        'id': courseDoc.id,
        'title': courseData['title'] ?? courseData['name'] ?? 'Untitled',
        'lessonCount': count,
        'category': courseData['category'] ?? 'General',
      });
    }

    _totalLessons = lessonCount;
    courseList.sort(
      (a, b) => (b['lessonCount'] as int)
          .compareTo(a['lessonCount'] as int),
    );
    _courseStats = courseList;
  }

  Future<void> _loadStudyMaterialStats() async {
    var materialsSnap =
        await _firestore.collection(StudyMaterialService.collectionName).get();
    if (materialsSnap.size == 0) {
      materialsSnap = await _firestore.collection('studyMaterials').get();
    }
    final materialDocs = materialsSnap.docs
        .where((doc) => doc.id != StudyMaterialService.metadataDocumentId)
        .toList();
    _totalStudyMaterials = materialDocs.length;

    final materials = <Map<String, dynamic>>[];
    for (final doc in materialDocs) {
      final data = doc.data();
      materials.add({
        'title': data['title'] ?? 'Untitled',
        'fileType': data['fileType'] ?? 'unknown',
        'course': data['course'] ?? '',
        'uploadedAt': data['uploadedAt'],
        'downloadCount': data['downloadCount'] ?? 0,
      });
    }
    materials.sort((a, b) {
      final aTime = a['uploadedAt'] as Timestamp?;
      final bTime = b['uploadedAt'] as Timestamp?;
      if (aTime == null && bTime == null) {
        return 0;
      }
      if (aTime == null) {
        return 1;
      }
      if (bTime == null) {
        return -1;
      }
      return bTime.compareTo(aTime);
    });
    _recentMaterials = materials.take(5).toList();
  }

  Future<void> _loadStudentStats() async {
    final usersSnap = await _firestore
        .collection('users')
        .where('role', isEqualTo: 'student')
        .get();
    _totalStudents = usersSnap.size;

    // If no role field, count all users as fallback
    if (_totalStudents == 0) {
      final allUsers = await _firestore.collection('users').get();
      _totalStudents = allUsers.size;
    }
  }

  Future<void> _loadVideoWatchStats() async {
    // Count total watch progress entries across all users
    final usersSnap = await _firestore.collection('users').get();
    var totalWatches = 0;
    final courseWatchCounts = <String, int>{};

    for (final userDoc in usersSnap.docs) {
      final watchSnap = await _firestore
          .collection('users')
          .doc(userDoc.id)
          .collection('watchProgress')
          .get();
      totalWatches += watchSnap.size;

      for (final watchDoc in watchSnap.docs) {
        final data = watchDoc.data();
        final courseId = data['courseId'] as String? ?? 'unknown';
        courseWatchCounts[courseId] = (courseWatchCounts[courseId] ?? 0) + 1;
      }
    }

    _totalVideoWatches = totalWatches;

    // Build top watched courses list
    final sortedEntries = courseWatchCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    _topWatchedCourses = [];
    for (final entry in sortedEntries.take(5)) {
      // Try to find course name
      var courseName = entry.key;
      final match = _courseStats.where((c) => c['id'] == entry.key);
      if (match.isNotEmpty) {
        courseName = match.first['title'] as String;
      }
      _topWatchedCourses.add({
        'courseId': entry.key,
        'courseName': courseName,
        'watchCount': entry.value,
      });
    }
  }

  Future<void> _loadQuizStats() async {
    final quizSnap = await _firestore.collection('quiz_sessions').get();
    _totalQuizAttempts = quizSnap.size;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
        title: Text(
          'Statistics Report',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStatistics,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadStatistics,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildOverviewCards(),
                    const SizedBox(height: 24),
                    _buildSectionHeader('Courses Overview', Icons.school),
                    const SizedBox(height: 12),
                    _buildCoursesList(),
                    const SizedBox(height: 24),
                    _buildSectionHeader('Recent Study Materials', Icons.description),
                    const SizedBox(height: 12),
                    _buildRecentMaterialsList(),
                    const SizedBox(height: 24),
                    _buildSectionHeader('Top Watched Courses', Icons.play_circle_fill),
                    const SizedBox(height: 12),
                    _buildTopWatchedList(),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
    );

  Widget _buildOverviewCards() => Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatTile(
                icon: Icons.book_outlined,
                label: 'Total Courses',
                value: '$_totalCourses',
                color: const Color(0xFF2563EB),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatTile(
                icon: Icons.play_lesson_outlined,
                label: 'Total Lessons',
                value: '$_totalLessons',
                color: const Color(0xFF7C3AED),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatTile(
                icon: Icons.file_copy_outlined,
                label: 'Study Materials',
                value: '$_totalStudyMaterials',
                color: const Color(0xFF06B6D4),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatTile(
                icon: Icons.people_outline,
                label: 'Total Students',
                value: '$_totalStudents',
                color: const Color(0xFFF59E0B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatTile(
                icon: Icons.visibility_outlined,
                label: 'Video Watches',
                value: '$_totalVideoWatches',
                color: const Color(0xFF10B981),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatTile(
                icon: Icons.quiz_outlined,
                label: 'Quiz Attempts',
                value: '$_totalQuizAttempts',
                color: const Color(0xFFEF4444),
              ),
            ),
          ],
        ),
      ],
    );

  Widget _buildStatTile({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) => Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            colors: [color.withValues(alpha: 0.08), color.withValues(alpha: 0.02)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );

  Widget _buildSectionHeader(String title, IconData icon) => Row(
      children: [
        Icon(icon, size: 22, color: const Color(0xFF2563EB)),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );

  Widget _buildCoursesList() {
    if (_courseStats.isEmpty) {
      return _buildEmptyCard('No courses found');
    }
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _courseStats.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final course = _courseStats[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF2563EB).withValues(alpha: 0.1),
              child: Text(
                '${index + 1}',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2563EB),
                ),
              ),
            ),
            title: Text(
              course['title'] as String,
              style: GoogleFonts.inter(fontWeight: FontWeight.w500),
            ),
            subtitle: Text(
              course['category'] as String,
              style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500]),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF7C3AED).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${course['lessonCount']} lessons',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF7C3AED),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecentMaterialsList() {
    if (_recentMaterials.isEmpty) {
      return _buildEmptyCard('No study materials uploaded yet');
    }
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _recentMaterials.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final mat = _recentMaterials[index];
          final fileType = (mat['fileType'] as String).toUpperCase();
          return ListTile(
            leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: _fileTypeColor(fileType).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  fileType,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: _fileTypeColor(fileType),
                  ),
                ),
              ),
            ),
            title: Text(
              mat['title'] as String,
              style: GoogleFonts.inter(fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              mat['course'] as String,
              style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500]),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.download, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  '${mat['downloadCount']}',
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopWatchedList() {
    if (_topWatchedCourses.isEmpty) {
      return _buildEmptyCard('No video watch data yet');
    }
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _topWatchedCourses.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final item = _topWatchedCourses[index];
          final watchCount = item['watchCount'] as int;
          final maxWatch = _topWatchedCourses.isNotEmpty
              ? (_topWatchedCourses[0]['watchCount'] as int)
              : 1;
          final progress = maxWatch > 0 ? watchCount / maxWatch : 0.0;

          return ListTile(
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.1),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Color(0xFF10B981),
                size: 22,
              ),
            ),
            title: Text(
              item['courseName'] as String,
              style: GoogleFonts.inter(fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey[200],
                valueColor: const AlwaysStoppedAnimation(Color(0xFF10B981)),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            trailing: Text(
              '$watchCount views',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF10B981),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyCard(String message) => Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(
            message,
            style: GoogleFonts.inter(color: Colors.grey[500], fontSize: 14),
          ),
        ),
      ),
    );

  Color _fileTypeColor(String type) {
    switch (type) {
      case 'PDF':
        return const Color(0xFFEF4444);
      case 'DOC':
      case 'DOCX':
        return const Color(0xFF2563EB);
      case 'PPTX':
      case 'PPT':
        return const Color(0xFFF59E0B);
      case 'XLSX':
      case 'XLS':
        return const Color(0xFF10B981);
      default:
        return Colors.grey;
    }
  }
}
