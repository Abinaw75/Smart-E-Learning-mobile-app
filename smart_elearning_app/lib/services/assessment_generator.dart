import '../../models/quiz_model.dart';

class AssessmentGenerator {
  /// Generates quiz questions based on video title and description
  static List<QuizQuestion> generateAssessmentFromVideo({
    required String courseId,
    required String videoTitle,
    required String videoDescription,
  }) {
    final questions = <QuizQuestion>[];
    var questionId = 1;

    // Question 1: Main topic understanding
    questions.add(
      QuizQuestion(
        id: questionId++,
        question: 'What is the primary focus of "$videoTitle"?',
        options: [
          videoTitle,
          'General overview',
          'Basic tutorials',
          'Advanced topics only'
        ],
        correctAnswerIndex: 0,
      ),
    );

    // Question 2: Key concept
    if (videoTitle.toLowerCase().contains('database')) {
      questions.add(
        QuizQuestion(
          id: questionId++,
          question: 'Which of the following is crucial in database management?',
          options: [
            'Data normalization and schema design',
            'Random data storage',
            'Unstructured data only',
            'No indexing needed'
          ],
          correctAnswerIndex: 0,
        ),
      );
    } else if (videoTitle.toLowerCase().contains('network')) {
      questions.add(
        QuizQuestion(
          id: questionId++,
          question: 'What is essential for advanced networking?',
          options: [
            'Understanding network protocols and architecture',
            'Basic ping commands',
            'Random IP allocation',
            'No security needed'
          ],
          correctAnswerIndex: 0,
        ),
      );
    } else if (videoTitle.toLowerCase().contains('devops') ||
        videoTitle.toLowerCase().contains('deployment')) {
      questions.add(
        QuizQuestion(
          id: questionId++,
          question: 'What is a key component of DevOps?',
          options: [
            'Continuous Integration and Continuous Deployment (CI/CD)',
            'Manual deployments only',
            'No automation',
            'Testing is optional'
          ],
          correctAnswerIndex: 0,
        ),
      );
    } else if (videoTitle.toLowerCase().contains('security')) {
      questions.add(
        QuizQuestion(
          id: questionId++,
          question: 'What is fundamental to IT security?',
          options: [
            'Encryption and authentication mechanisms',
            'Ignoring vulnerabilities',
            'No security protocols',
            'Weak passwords are fine'
          ],
          correctAnswerIndex: 0,
        ),
      );
    } else if (videoTitle.toLowerCase().contains('infrastructure')) {
      questions.add(
        QuizQuestion(
          id: questionId++,
          question: 'What is important in IT infrastructure?',
          options: [
            'Scalability and reliability',
            'Single point failure is okay',
            'No redundancy needed',
            'Downtime is acceptable'
          ],
          correctAnswerIndex: 0,
        ),
      );
    } else {
      questions.add(
        QuizQuestion(
          id: questionId++,
          question: 'What is a key learning outcome from this course?',
          options: [
            _extractMainConcept(videoDescription),
            'General knowledge',
            'Basic understanding',
            'No specific skills'
          ],
          correctAnswerIndex: 0,
        ),
      );
    }

    // Question 3: Application based
    questions
      ..add(
        QuizQuestion(
          id: questionId++,
          question:
              'How can you apply the concepts from "$videoTitle" in practice?',
          options: [
            'Implement the learned techniques in real-world projects',
            'Ignore practical applications',
            'Theory only, no practice',
            'Memorization is enough'
          ],
          correctAnswerIndex: 0,
        ),
      )
      // Question 4: Best practice
      ..add(
        QuizQuestion(
          id: questionId++,
          question: 'What is best practice for this topic?',
          options: [
            'Follow industry standards and documentation',
            'Use any random approach',
            'No standards needed',
            'Skip best practices'
          ],
          correctAnswerIndex: 0,
        ),
      )
      // Question 5: Understanding check
      ..add(
        QuizQuestion(
          id: questionId++,
          question: 'Which statement about this topic is CORRECT?',
          options: [
            'Continuous learning and practice are essential',
            'One-time learning is sufficient',
            'Experience is not important',
            'Certification is unnecessary'
          ],
          correctAnswerIndex: 0,
        ),
      );

    return questions;
  }

  /// Extract main concept from description
  static String _extractMainConcept(String description) {
    final words = description.split(' ');
    if (words.length > 3) {
      return '${words.take(4).join(' ')}...';
    }
    return description;
  }

  /// Get difficulty level based on video title
  static String getDifficultyLevel(String videoTitle) {
    if (videoTitle.toLowerCase().contains('advanced') ||
        videoTitle.toLowerCase().contains('expert')) {
      return 'Advanced';
    } else if (videoTitle.toLowerCase().contains('fundamental') ||
        videoTitle.toLowerCase().contains('basics') ||
        videoTitle.toLowerCase().contains('intro')) {
      return 'Beginner';
    }
    return 'Intermediate';
  }

  /// Get estimated time to complete assessment
  static int getEstimatedTime(int questionCount) =>
      questionCount * 2; // 2 minutes per question
}
