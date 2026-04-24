import 'package:flutter/material.dart';
import '../models/lesson_model.dart';

class LessonTile extends StatelessWidget {
  const LessonTile({
    required this.lesson,
    required this.lessonNumber,
    required this.onTap,
    super.key,
  });
  final Lesson lesson;
  final int lessonNumber;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                'L$lessonNumber',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
          ),
          title: Text(
            lesson.title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          subtitle: Text(
            '${lesson.durationMinutes} minutes',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 13,
            ),
          ),
          trailing: Icon(
            Icons.play_circle_fill,
            color: Colors.blue[600],
            size: 28,
          ),
          onTap: onTap,
        ),
      );
}
