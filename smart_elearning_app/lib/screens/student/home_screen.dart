import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/course_model.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/modern_course_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.user,
    super.key,
  });
  final User user;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<dynamic>> _studyMaterialsFuture;
  late Future<List<Course>> _inProgressCoursesFuture;
  late Future<List<Course>> _popularCoursesFuture;
  int _availableCoursesCount = 0;
  int _completedCount = 0;
  bool _statsLoading = true;

  // Search state
  String _searchQuery = '';
  List<Course> _allCourses = [];
  List<Course> _filteredCourses = [];

  // Real data from database
  Map<String, double> _courseProgress = {};

  @override
  void initState() {
    super.initState();
    _studyMaterialsFuture = _loadStudyMaterials();
    _inProgressCoursesFuture = _fetchUserInProgressCourses();
    _popularCoursesFuture = _fetchPopularCourses();
    _fetchUserStats();
    _fetchAllCourses();
    _loadCourseProgress();
  }

  /// ✅ Fetch all courses from Firestore
  Future<void> _fetchAllCourses() async {
    try {
      final firestore = FirebaseFirestore.instance;
      final snapshot = await firestore.collection('courses').get();

      final courses =
          snapshot.docs.map((doc) => Course.fromJson(doc.data())).toList();

      if (mounted) {
        setState(() {
          _allCourses = courses;
          _filteredCourses = courses;
        });
      }
    } on Exception catch (e) {
      debugPrint('Error fetching courses: $e');
    }
  }

  /// ✅ Fetch user's in-progress courses from Firestore
  Future<List<Course>> _fetchUserInProgressCourses() async {
    try {
      final firestore = FirebaseFirestore.instance;
      final userId = widget.user.id;

      // Get user's in-progress sessions
      final progressSnapshot = await firestore
          .collection('userProgress')
          .where('userId', isEqualTo: userId)
          .where('isCompleted', isEqualTo: false)
          .orderBy('lastAccessedAt', descending: true)
          .limit(5)
          .get();

      final courseIds = progressSnapshot.docs
          .map((doc) => doc['courseId'] as String)
          .toList();

      if (courseIds.isEmpty) {
        return [];
      }

      // Fetch course details
      final coursesSnapshot = await firestore
          .collection('courses')
          .where(FieldPath.documentId, whereIn: courseIds)
          .get();

      final courses = coursesSnapshot.docs
          .map((doc) => Course.fromJson(doc.data()))
          .toList();

      return courses;
    } on Exception catch (e) {
      debugPrint('Error fetching in-progress courses: $e');
      return [];
    }
  }

  /// ✅ Fetch popular courses from Firestore (sorted by rating and views)
  Future<List<Course>> _fetchPopularCourses() async {
    try {
      final firestore = FirebaseFirestore.instance;

      // Get approved courses sorted by rating
      final snapshot = await firestore
          .collection('courses')
          .where('status', isEqualTo: 'Approved')
          .orderBy('rating', descending: true)
          .orderBy('views', descending: true)
          .limit(8)
          .get();

      final courses =
          snapshot.docs.map((doc) => Course.fromJson(doc.data())).toList();

      return courses;
    } on Exception catch (e) {
      debugPrint('Error fetching popular courses: $e');
      return [];
    }
  }

  /// ✅ Load user's progress for each course
  Future<void> _loadCourseProgress() async {
    try {
      final firestore = FirebaseFirestore.instance;
      final userId = widget.user.id;

      final progressSnapshot = await firestore
          .collection('userProgress')
          .where('userId', isEqualTo: userId)
          .get();

      final progressMap = <String, double>{};
      for (final doc in progressSnapshot.docs) {
        final courseId = doc['courseId'] as String;
        final videoTotalTime = (doc['videoTotalTime'] as num?)?.toDouble() ?? 1;
        final videoPlaybackTime =
            (doc['videoPlaybackTime'] as num?)?.toDouble() ?? 0;
        final progress = (videoPlaybackTime / videoTotalTime) * 100;
        progressMap[courseId] = progress.clamp(0, 100);
      }

      if (mounted) {
        setState(() {
          _courseProgress = progressMap;
        });
      }
    } on Exception catch (e) {
      debugPrint('Error loading course progress: $e');
    }
  }

  /// ✅ Filter courses based on search query
  void _filterCourses(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
      if (_searchQuery.isEmpty) {
        _filteredCourses = _allCourses;
      } else {
        _filteredCourses = _allCourses
            .where((course) =>
                course.title.toLowerCase().contains(_searchQuery) ||
                course.description.toLowerCase().contains(_searchQuery) ||
                course.instructor.toLowerCase().contains(_searchQuery))
            .toList();
      }
    });
  }

  /// ✅ Fetch real-time stats from Firestore
  Future<void> _fetchUserStats() async {
    try {
      final firestore = FirebaseFirestore.instance;
      final userId = widget.user.id;

      // Get total available courses count
      final coursesSnapshot = await firestore.collection('courses').get();

      // Get completed courses count
      final completedSnapshot = await firestore
          .collection('userProgress')
          .where('userId', isEqualTo: userId)
          .where('isCompleted', isEqualTo: true)
          .get();

      if (mounted) {
        setState(() {
          _availableCoursesCount = coursesSnapshot.size;
          _completedCount = completedSnapshot.size;
          _statsLoading = false;
        });
      }
    } on Exception catch (e) {
      debugPrint('Error fetching stats: $e');
      if (mounted) {
        setState(() {
          _statsLoading = false;
        });
      }
    }
  }

  Future<List<dynamic>> _loadStudyMaterials() async {
    try {
      final response = await ApiService.getResources();
      if (response['success'] == true) {
        return response['resources'] as List<dynamic>;
      }
      return [];
    } on Exception catch (e) {
      debugPrint('Error loading study materials: $e');
      return [];
    }
  }

  Future<void> _downloadFile(String url, String fileName) async {
    try {
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open file')),
          );
        }
      }
    } on Exception catch (e) {
      debugPrint('Error downloading file: $e');
    }
  }

  String _getFileIcon(String fileType) {
    switch (fileType.toUpperCase()) {
      case 'PDF':
        return '📄';
      case 'DOC':
      case 'DOCX':
        return '📝';
      case 'PPTX':
        return '📊';
      case 'XLSX':
      case 'XLS':
        return '📈';
      case 'ZIP':
      case 'RAR':
        return '📦';
      default:
        return '📁';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header with Gradient
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryColor,
                      AppTheme.secondaryColor,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    // Decorative circles
                    Positioned(
                      top: -40,
                      right: -40,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -20,
                      left: -30,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                    ),
                    // Content
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // Profile Avatar
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.4),
                                width: 2,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 36,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.2),
                              backgroundImage: widget.user.profileImage != null
                                  ? NetworkImage(widget.user.profileImage!)
                                  : null,
                              child: widget.user.profileImage == null
                                  ? const Icon(
                                      Icons.person_rounded,
                                      size: 36,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          // User Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  'Welcome back, ${widget.user.name.split(' ')[0]}! 👋',
                                  style: GoogleFonts.poppins(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Keep learning and growing',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: Colors.white.withValues(alpha: 0.8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Search Bar and Quick Actions
          SliverToBoxAdapter(
            child: Container(
              color: isDark ? AppTheme.darkBg : AppTheme.lightBg,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search
                  SearchInputField(
                    onChanged: _filterCourses,
                  ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.3),
                  const SizedBox(height: 20),
                  // Quick Stats
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          label: 'Available',
                          value: _statsLoading
                              ? '...'
                              : _availableCoursesCount.toString(),
                          icon: Icons.book_outlined,
                          color: AppTheme.primaryColor,
                        )
                            .animate()
                            .fadeIn(duration: 400.ms, delay: 100.ms)
                            .slideX(begin: -0.2),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          label: 'Completed',
                          value: _statsLoading
                              ? '...'
                              : _completedCount.toString(),
                          icon: Icons.check_circle_outline_rounded,
                          color: AppTheme.successColor,
                        )
                            .animate()
                            .fadeIn(duration: 400.ms, delay: 150.ms)
                            .slideX(begin: -0.2),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Continue Learning Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Continue Learning',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      TextButton(
                        onPressed: () {
                          // Navigate to continue learning
                        },
                        child: const Text('View All'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Continue Learning Cards (Horizontal Scroll)
          SliverToBoxAdapter(
            child: FutureBuilder<List<Course>>(
              future: _inProgressCoursesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(
                    height: 280,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final inProgressCourses = snapshot.data ?? [];

                if (inProgressCourses.isEmpty) {
                  return const SizedBox.shrink();
                }

                return SizedBox(
                  height: 280,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20, bottom: 20),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: inProgressCourses.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final course = inProgressCourses[index];
                        final progress = _courseProgress[course.id] ?? 0.0;
                        return SizedBox(
                          width: 260,
                          child: ModernCourseCard(
                            title: course.title,
                            instructor: course.instructor,
                            imageUrl: course.youtubeUrl,
                            rating: course.rating,
                            lessonCount: 12,
                            progress: progress,
                            category: 'Continue Learning',
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/course-detail',
                                arguments: course,
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          // Recommended Courses Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Popular Courses',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      TextButton(
                        onPressed: () {
                          // Navigate to all courses
                        },
                        child: const Text('View All'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Popular Courses Grid
          SliverToBoxAdapter(
            child: FutureBuilder<List<Course>>(
              future: _popularCoursesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  );
                }

                final popularCourses = snapshot.data ?? [];

                if (popularCourses.isEmpty) {
                  return const SizedBox.shrink();
                }

                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: popularCourses.length,
                    itemBuilder: (context, index) {
                      final course = popularCourses[index];
                      return ModernCourseCard(
                        title: course.title,
                        instructor: course.instructor,
                        imageUrl: course.youtubeUrl,
                        rating: course.rating,
                        lessonCount: 10,
                        progress: _courseProgress[course.id] ?? 0.0,
                        category: 'Popular',
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/course-detail',
                            arguments: course,
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: 20),
          ),
          // ✅ Study Materials Section Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Study Materials',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  TextButton(
                    onPressed: () {
                      // Navigate to all resources
                    },
                    child: const Text('View All'),
                  ),
                ],
              ),
            ),
          ),
          // ✅ Study Materials List
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: FutureBuilder<List<dynamic>>(
                future: _studyMaterialsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError || snapshot.data!.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.library_books_outlined,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No study materials yet',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final materials = snapshot.data ?? [];
                  return SingleChildScrollView(
                    child: Column(
                      children: List.generate(
                        materials.length,
                        (index) => _buildStudyMaterialCard(
                          context: context,
                          material: materials[index],
                          isDark: isDark,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildStudyMaterialCard({
    required BuildContext context,
    required dynamic material,
    required bool isDark,
  }) {
    final title = material['title'] ?? 'Untitled';
    final description = material['description'] ?? '';
    final fileType = material['fileType'] ?? 'FILE';
    final department = material['department'] ?? 'Department';
    final url = material['url'] ?? '';
    final fileIcon = _getFileIcon(fileType);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              if (isDark) Colors.grey.shade800 else Colors.blue.shade50,
              if (isDark) Colors.grey.shade700 else Colors.blue.shade100,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row with File Icon
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // File Icon
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      fileIcon,
                      style: const TextStyle(fontSize: 32),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Title and Course
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        department,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Description
            Text(
              description,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: Colors.grey[700],
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            // File Type and Download Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    fileType,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _downloadFile(url, title),
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: const Text('Download'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
