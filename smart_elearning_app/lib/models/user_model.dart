class User {
  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.completedCoursesCount = 0,
    this.profileImage,
    this.registrationNumber,
    this.batch,
  });
  final String id;
  final String name;
  final String email;
  final String role; // 'Student', 'Staff', 'Admin'
  final int completedCoursesCount;
  final String? profileImage;
  final String? registrationNumber;
  final String? batch;
}
