import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';
import '../../services/study_material_service.dart';
import 'create_course_session_screen.dart';
import 'create_quiz_screen.dart';
import 'manage_videos_screen.dart';
import 'statistics_report_screen.dart';
import 'upload_study_material_screen.dart';

class StaffDashboard extends StatefulWidget {
  const StaffDashboard({super.key});

  @override
  State<StaffDashboard> createState() => _StaffDashboardState();
}

class _StaffDashboardState extends State<StaffDashboard> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int _totalCourses = 0;
  int _totalMaterials = 0;
  int _totalStudents = 0;
  bool _statsLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final results = await Future.wait([
        _firestore.collection('courses').get(),
        _firestore.collection('users').get(),
      ]);
      final materialCount = await StudyMaterialService.getStudyMaterialCount();
      if (mounted) {
        setState(() {
          _totalCourses = results[0].size;
          _totalMaterials = materialCount;
          _totalStudents = results[1].size;
          _statsLoaded = true;
        });
      }
    } on Exception catch (e) {
      debugPrint('Error loading stats: $e');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Staff Dashboard'),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Course Management',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              // Create Course Session Card (for grouping courses)
              _buildActionCard(
                context: context,
                icon: Icons.collections_bookmark,
                title: 'Create Course Session',
                subtitle: 'Group related courses into sessions',
                color: Colors.orange,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const CreateCourseSessionScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 15),
              // Upload Study Material Card
              _buildActionCard(
                context: context,
                icon: Icons.upload_file_outlined,
                title: 'Upload Study Material',
                subtitle: 'Upload documents, PDFs, and notes',
                color: Colors.blue,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const UploadStudyMaterialScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 15),
              // Create Quiz Card
              _buildActionCard(
                context: context,
                icon: Icons.quiz_outlined,
                title: 'Create Quiz',
                subtitle: 'Create a new quiz question',
                color: Colors.green,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const CreateQuizScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 15),
              // Manage Videos Card
              _buildActionCard(
                context: context,
                icon: Icons.video_library,
                title: 'Manage Videos',
                subtitle: 'Edit, modify, or delete uploaded videos',
                color: Colors.purple,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const ManageVideosScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),
              // Statistics Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Statistics',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const StatisticsReportScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.bar_chart, size: 18),
                    label: Text(
                      'Full Report',
                      style: GoogleFonts.inter(fontSize: 13),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.book,
                      label: 'Total Courses',
                      value: _statsLoaded ? '$_totalCourses' : '...',
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.file_copy,
                      label: 'Study Materials',
                      value: _statsLoaded ? '$_totalMaterials' : '...',
                      color: Colors.purple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.people,
                      label: 'Total Students',
                      value: _statsLoaded ? '$_totalStudents' : '...',
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              // Logout Button
              ElevatedButton.icon(
                onPressed: () async {
                  // Show confirmation dialog
                  await showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Logout'),
                      content: const Text('Are you sure you want to logout?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () async {
                            await AuthService.logout();
                            if (context.mounted) {
                              await Navigator.of(context)
                                  .pushNamedAndRemoveUntil(
                                '/login',
                                (route) => false,
                              );
                            }
                          },
                          child: const Text('Logout',
                              style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
            ],
          ),
        ),
      );

  Widget _buildActionCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) =>
      Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 32),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, size: 18),
              ],
            ),
          ),
        ),
      );

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) =>
      Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 12),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
}
