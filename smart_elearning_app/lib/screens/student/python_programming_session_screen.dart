import 'package:flutter/material.dart';

import '../../models/course_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import './course_details_tab_screen.dart';

class PythonProgrammingSessionScreen extends StatefulWidget {
  const PythonProgrammingSessionScreen({super.key});

  @override
  State<PythonProgrammingSessionScreen> createState() =>
      _PythonProgrammingSessionScreenState();
}

class _PythonProgrammingSessionScreenState
    extends State<PythonProgrammingSessionScreen> {
  late List<Course> _pythonCourses;
  late List<dynamic> _apiPythonCourses;
  bool _isLoadingApiCourses = true;

  @override
  void initState() {
    super.initState();
    _pythonCourses = [];
    _apiPythonCourses = [];
    _loadPythonCourses();
  }

  Future<void> _loadPythonCourses() async {
    try {
      // Load API courses and filter for Python
      final result = await ApiService.getCourses();
      var pythonApiCourses = <dynamic>[];

      if (result['success']) {
        pythonApiCourses = (result['courses'] ?? [])
            .where((course) =>
                course['department'] == 'IT' &&
                course['status'] == 'Approved' &&
                (course['title'].toString().toLowerCase().contains('python') ||
                    course['title'].toString().toLowerCase().contains('kcet')))
            .toList();
      }

      if (mounted) {
        setState(() {
          _pythonCourses = [];
          _apiPythonCourses = pythonApiCourses;
          _isLoadingApiCourses = false;
        });
      }
    } on Exception {
      if (mounted) {
        setState(() {
          _isLoadingApiCourses = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final allPythonCourses = [..._apiPythonCourses, ..._pythonCourses];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Python Programming Session'),
        elevation: 0,
        backgroundColor: AppTheme.primaryColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: allPythonCourses.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.school_outlined,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No Python courses available',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Check back soon for Python programming courses',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            )
          : CustomScrollView(
              slivers: [
                // Header Section
                SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.1),
                      border: Border(
                        bottom: BorderSide(
                          color: Colors.grey[200]!,
                          width: 1,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.code,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Python Fundamentals',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '${allPythonCourses.length} courses '
                                    'available',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.blue[200]!,
                            ),
                          ),
                          child: const Text(
                            'Master Python programming from basics to '
                            'advanced concepts',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.blue,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Python Courses Grid
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final course = allPythonCourses[index];
                        if (course is Map<String, dynamic>) {
                          return _PythonApiCourseCard(course: course);
                        } else {
                          return _PythonCourseCard(course: course as Course);
                        }
                      },
                      childCount: allPythonCourses.length,
                    ),
                  ),
                ),
                // Loading indicator if API still loading
                if (_isLoadingApiCourses)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.blue[400]!,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Loading more Python courses...',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _PythonCourseCard extends StatelessWidget {
  const _PythonCourseCard({required this.course});
  final Course course;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => CourseDetailsTabScreen(
                course: course,
              ),
            ),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.blue[300] ?? Colors.blue,
                      Colors.blue[600] ?? Colors.blueAccent,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.code_rounded,
                    size: 48,
                    color: Colors.white,
                  ),
                ),
              ),
              // Course Code
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: Text(
                  'COURSE-${course.id}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6B7280),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              // Course Title
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Text(
                  course.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1a1a1a),
                    height: 1.3,
                  ),
                ),
              ),
              // Instructor
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: Text(
                  course.instructor,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ),
              // Rating
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                child: Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(
                      course.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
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

class _PythonApiCourseCard extends StatelessWidget {
  const _PythonApiCourseCard({required this.course});
  final Map<String, dynamic> course;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => CourseDetailsTabScreen(
                course: Course(
                  id: course['_id'].toString(),
                  title: course['title'] ?? 'Unknown Course',
                  instructor: course['instructor'] ?? 'Unknown Instructor',
                  department: course['department'] ?? 'IT',
                  rating: (course['rating'] as num?)?.toDouble() ?? 4.0,
                  ratingCount: (course['ratingCount'] as num?)?.toInt() ?? 0,
                  status: course['status'] ?? 'Approved',
                  description: course['description'] ?? '',
                  youtubeUrl: course['youtubeUrl'] ?? '',
                  views: (course['views'] as num?)?.toInt() ?? 0,
                  enrollments: (course['enrollments'] as num?)?.toInt() ?? 0,
                  createdBy: course['createdBy'] ?? '',
                  createdAt: DateTime.now(),
                ),
              ),
            ),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.orange[300] ?? Colors.orange,
                      Colors.orange[600] ?? Colors.deepOrange,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.code_rounded,
                    size: 48,
                    color: Colors.white,
                  ),
                ),
              ),
              // Course ID
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: Text(
                  'COURSE-${course['_id'].toString().substring(0, 8)}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6B7280),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              // Course Title
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Text(
                  course['title'] ?? 'Unknown',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1a1a1a),
                    height: 1.3,
                  ),
                ),
              ),
              // Instructor
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: Text(
                  course['instructor'] ?? 'Unknown',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ),
              // Rating
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                child: Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(
                      ((course['rating'] as num?)?.toDouble() ?? 4.0)
                          .toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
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
