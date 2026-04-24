const express = require('express');
const Quiz = require('../models/Quiz');
const Course = require('../models/Course');
const { verifyToken, checkRole } = require('../middleware/auth');

const router = express.Router();

// Helper: Create quiz for a course with auto-generated questions
router.post(
  '/initialize-course-quiz',
  verifyToken,
  checkRole(['Admin', 'Staff']),
  async (req, res) => {
    try {
      const { courseId, videoTitle } = req.body;

      if (!courseId) {
        return res.status(400).json({
          success: false,
          message: 'Please provide courseId',
        });
      }

      // Check if course exists
      const course = await Course.findById(courseId);
      if (!course) {
        return res.status(404).json({
          success: false,
          message: 'Course not found',
        });
      }

      // Check if quiz already exists for this course
      const existingQuiz = await Quiz.findOne({ courseId });
      if (existingQuiz) {
        return res.status(400).json({
          success: false,
          message: 'Quiz already exists for this course',
        });
      }

      // Generate quiz questions based on video title and description
      const questions = _generateQuestions(
        course.title,
        course.description,
        videoTitle || course.title
      );

      // Create quiz
      const quiz = new Quiz({
        courseId,
        title: `${course.title} Assessment`,
        description: `Test your knowledge about ${course.title}`,
        questions,
        passingScore: 100, // All questions must be correct
        maxAttempts: 3,
        createdBy: req.user.id,
      });

      await quiz.save();

      res.status(201).json({
        success: true,
        message: 'Quiz initialized successfully',
        quiz: {
          id: quiz._id,
          title: quiz.title,
          totalQuestions: quiz.questions.length,
          passingScore: quiz.passingScore,
        },
      });
    } catch (error) {
      res.status(500).json({
        success: false,
        message: 'Error initializing quiz',
        error: error.message,
      });
    }
  }
);

// Helper function to generate quiz questions
function _generateQuestions(courseTitle, description, videoTitle) {
  // Generate 5 questions based on course content
  const questions = [
    {
      question: `What is the main topic covered in the "${videoTitle}" video?`,
      options: [
        { text: courseTitle, isCorrect: true },
        { text: 'General Introduction to Technology', isCorrect: false },
        { text: 'Advanced Project Management', isCorrect: false },
        { text: 'Basic Computer Skills', isCorrect: false },
      ],
      explanation: `The video focuses on ${courseTitle} as its main topic.`,
    },
    {
      question: `Based on the "${courseTitle}" content, which of the following is a key concept?`,
      options: [
        {
          text: 'Understanding core principles and their applications',
          isCorrect: true,
        },
        { text: 'Avoiding learning new concepts', isCorrect: false },
        { text: 'Ignoring best practices', isCorrect: false },
        { text: 'Using outdated methods', isCorrect: false },
      ],
      explanation:
        'The video emphasizes understanding core principles and applying them practically.',
    },
    {
      question: `What skill improvement can you achieve by completing this "${courseTitle}" course?`,
      options: [
        { text: 'Enhanced knowledge in the subject matter', isCorrect: true },
        { text: 'Reduced technical abilities', isCorrect: false },
        { text: 'No practical application', isCorrect: false },
        { text: 'Only theoretical knowledge', isCorrect: false },
      ],
      explanation:
        'This course provides both theoretical knowledge and practical skills in ' +
        courseTitle,
    },
    {
      question: `According to the video content, what is important for success in ${courseTitle}?`,
      options: [
        { text: 'Practice and continuous learning', isCorrect: true },
        { text: 'Avoiding practice', isCorrect: false },
        { text: 'Not paying attention to details', isCorrect: false },
        { text: 'Learning alone without resources', isCorrect: false },
      ],
      explanation:
        'The video highlights that consistent practice and continuous learning are essential for mastering ' +
        courseTitle,
    },
    {
      question: `What certification or benefit comes from completing this "${courseTitle}" assessment?`,
      options: [
        {
          text: 'Verification of your understanding and completion',
          isCorrect: true,
        },
        { text: 'Automatic job placement', isCorrect: false },
        { text: 'No benefit at all', isCorrect: false },
        { text: 'Free premium subscriptions', isCorrect: false },
      ],
      explanation:
        'Completing this assessment verifies your understanding of ' +
        courseTitle +
        ' and confirms course completion.',
    },
  ];

  return questions;
}

module.exports = router;
