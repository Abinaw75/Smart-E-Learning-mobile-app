class Lesson {
  Lesson({
    required this.id,
    required this.title,
    required this.videoUrl,
    required this.durationMinutes,
    required this.description,
  });
  final int id;
  final String title;
  final String videoUrl;
  final int durationMinutes;
  final String description;
}
