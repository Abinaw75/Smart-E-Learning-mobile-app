import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/course_model.dart';
import '../../services/api_service.dart';
import '../../services/course_session_service.dart';
import '../../theme/app_theme.dart';
import 'course_detail_screen.dart';

class DepartmentCoursesScreen extends StatefulWidget {
  const DepartmentCoursesScreen({required this.department, super.key});

  final String department;

  @override
  State<DepartmentCoursesScreen> createState() =>
      _DepartmentCoursesScreenState();
}

class _DepartmentCoursesScreenState extends State<DepartmentCoursesScreen> {
  late List<Course> courses;
  late Future<List<dynamic>> _studyMaterialsFuture;
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadCourses();
    _studyMaterialsFuture = _loadStudyMaterials();
  }

  Future<void> _loadCourses() async {
    try {
      setState(() {
        isLoading = true;
        error = null;
      });

      final sessions =
          await CourseSessionService.getSessionsByDepartment(widget.department);

      // Convert session objects to Course objects using fromJson
      final loadedCourses = <Course>[];
      for (final session in sessions) {
        final course = Course.fromJson(session);
        loadedCourses.add(course);
      }

      if (mounted) {
        setState(() {
          courses = loadedCourses;
          isLoading = false;
        });
      }
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          error = 'Error loading courses: $e';
          isLoading = false;
          courses = [];
        });
      }
      debugPrint('Error loading courses: $e');
    }
  }

  Future<List<dynamic>> _loadStudyMaterials() async {
    try {
      final response = await ApiService.getResources(
        department: widget.department,
      );
      if (response['success'] == true) {
        return response['resources'] as List<dynamic>;
      }
      return [];
    } on Exception catch (e) {
      debugPrint('Error loading study materials: $e');
      return [];
    }
  }

  Future<void> _openLink(String url) async {
    try {
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      }
    } on Exception catch (e) {
      debugPrint('Error opening link: $e');
    }
  }

  Color _getDepartmentColor(String dept) {
    switch (dept) {
      case 'CSE':
        return const Color(0xFF2563EB);
      case 'IT':
        return const Color(0xFF7C3AED);
      case 'AIDS':
        return const Color(0xFFEC4899);
      case 'MECH':
        return const Color(0xFFEA580C);
      case 'MECHATRONIC':
        return const Color(0xFF16A34A);
      case 'CIVIL':
        return const Color(0xFF0891B2);
      case 'EEE':
        return const Color(0xFFD97706);
      case 'ECE':
        return const Color(0xFF7C2D12);
      default:
        return AppTheme.accentColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final deptColor = _getDepartmentColor(widget.department);

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }
      },
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            // Header
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              elevation: 0,
              backgroundColor: Colors.transparent,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        deptColor,
                        deptColor.withValues(alpha: 0.7),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Stack(
                    children: [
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
                        bottom: -30,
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
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 70, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              widget.department,
                              style: GoogleFonts.poppins(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.school_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    isLoading
                                        ? 'Loading...'
                                        : '${courses.length} courses',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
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
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded,
                    color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            // Courses List
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: isLoading
                  ? SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: Column(
                            children: [
                              CircularProgressIndicator(
                                color: deptColor,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Loading courses...',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : error != null
                      ? SliverToBoxAdapter(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(40),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.error_outline_rounded,
                                    size: 64,
                                    color: deptColor.withValues(alpha: 0.3),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    error!,
                                    style:
                                        Theme.of(context).textTheme.bodyLarge,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton(
                                    onPressed: _loadCourses,
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : courses.isEmpty
                          ? SliverToBoxAdapter(
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(40),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.school_rounded,
                                        size: 64,
                                        color: deptColor.withValues(alpha: 0.3),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'No courses available',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          : SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final course = courses[index];
                                  return _CourseCard(
                                    course: course,
                                    color: deptColor,
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              CourseDetailScreen(
                                            course: course,
                                          ),
                                        ),
                                      );
                                    },
                                  ).animate().fadeIn(duration: 400.ms).slideX(
                                      begin: -0.2,
                                      delay:
                                          Duration(milliseconds: index * 50));
                                },
                                childCount: courses.length,
                              ),
                            ),
            ),
            // Study Materials Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Study Materials',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: FutureBuilder<List<dynamic>>(
                future: _studyMaterialsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: CircularProgressIndicator(
                            color: _getDepartmentColor(widget.department),
                          ),
                        ),
                      ),
                    );
                  }

                  if (snapshot.hasError ||
                      snapshot.data == null ||
                      snapshot.data!.isEmpty) {
                    return SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.library_books_outlined,
                                size: 48,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No study materials yet',
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  final materials = snapshot.data!;
                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final material = materials[index] as Map<String, dynamic>;
                        final fileType = (material['fileType'] ?? 'FILE')
                            .toString()
                            .toUpperCase();
                        final fileIcon = _getFileIcon(fileType);

                        return _StudyMaterialCard(
                          material: material,
                          fileIcon: fileIcon,
                          color:
                              _getDepartmentColor(widget.department),
                          onOpen: () => _openLink(material['url'] ?? ''),
                        )
                            .animate()
                            .fadeIn(duration: 400.ms)
                            .slideX(
                              begin: 0.2,
                              delay: Duration(milliseconds: index * 50),
                            );
                      },
                      childCount: materials.length,
                    ),
                  );
                },
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: 20),
            ),
          ],
        ),
      ),
    );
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
      case 'LINK':
        return '🔗';
      default:
        return '📁';
    }
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({
    required this.course,
    required this.color,
    required this.onTap,
  });

  final Course course;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: isDark ? AppTheme.darkCardBg : AppTheme.lightCardBg,
          border: Border.all(
            color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Course Icon with Color
            Container(
              width: 80,
              height: 100,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  bottomLeft: Radius.circular(14),
                ),
                gradient: LinearGradient(
                  colors: [
                    color.withValues(alpha: 0.7),
                    color.withValues(alpha: 0.5),
                  ],
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.book_rounded,
                  size: 40,
                  color: Colors.white,
                ),
              ),
            ),
            // Course Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppTheme.darkText : AppTheme.lightText,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'by ${course.instructor}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: isDark ? AppTheme.darkHint : AppTheme.lightHint,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: Color(0xFFFB923C),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${course.rating}',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color:
                                isDark ? AppTheme.darkText : AppTheme.lightText,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.people_rounded,
                          size: 13,
                          color: color,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${course.enrollments} enrolled',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color:
                                isDark ? AppTheme.darkHint : AppTheme.lightHint,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Arrow
            Padding(
              padding: const EdgeInsets.all(14),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudyMaterialCard extends StatelessWidget {
  const _StudyMaterialCard({
    required this.material,
    required this.fileIcon,
    required this.color,
    required this.onOpen,
  });

  final Map<String, dynamic> material;
  final String fileIcon;
  final Color color;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final title = material['title'] ?? 'Untitled Material';
    final description = material['description'] ?? '';
    final fileType = (material['fileType'] ?? 'FILE').toString().toUpperCase();

    return GestureDetector(
      onTap: onOpen,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: isDark ? AppTheme.darkCardBg : AppTheme.lightCardBg,
          border: Border.all(
            color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withValues(alpha: 0.1),
                    ),
                    child: Center(
                      child: Text(
                        fileIcon,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? AppTheme.darkText
                                : AppTheme.lightText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          fileType,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.download_rounded,
                    size: 20,
                    color: color,
                  ),
                ],
              ),
              if (description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: isDark ? AppTheme.darkHint : AppTheme.lightHint,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
