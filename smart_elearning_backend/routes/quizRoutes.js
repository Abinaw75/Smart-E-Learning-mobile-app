const express = require('express');
const Quiz = require('../models/Quiz');
const UserQuizProgress = require('../models/UserQuizProgress');
const Course = require('../models/Course');
const { verifyToken, checkRole } = require('../middleware/auth');

const router = express.Router();

// Staff/Admin: Create quiz for a course
router.post(
  '/create-quiz',
  verifyToken,
  checkRole(['Staff', 'Admin']),
  async (req, res) => {
    try {
      const { courseId, title, description, questions, passingScore } = req.body;

      // Validate input
      if (!courseId || !title || !questions || questions.length < 1) {
        return res.status(400).json({
          success: false,
          message: 'Please provide courseId, title, and at least 1 question.',
        });
      }

      // Check if course exists and user created it or is admin
      const course = await Course.findById(courseId);
      if (!course) {
        return res.status(404).json({
          success: false,
          message: 'Course not found.',
        });
      }

      if (
        course.createdBy.toString() !== req.user.id &&
        req.user.role !== 'Admin'
      ) {
        return res.status(403).json({
          success: false,
          message: 'You can only create quiz for your own courses.',
        });
      }

      // Create quiz
      const quiz = new Quiz({
        courseId,
        title,
        description: description || '',
        questions: questions.map((q) => ({
          question: q.question,
          options: q.options, // Array of { text, isCorrect }
          explanation: q.explanation || '',
        })),
        passingScore: passingScore || 100,
        createdBy: req.user.id,
      });

      await quiz.save();

      res.status(201).json({
        success: true,
        message: 'Quiz created successfully.',
        quiz: {
          id: quiz._id,
          title: quiz.title,
          courseId: quiz.courseId,
          questionCount: quiz.questions.length,
        },
      });
    } catch (error) {
      res.status(500).json({
        success: false,
        message: 'Error creating quiz.',
        error: error.message,
      });
    }
  }
);

// Student: Get quiz for a course (without answers)
router.get('/quiz/:courseId', verifyToken, async (req, res) => {
  try {
    const { courseId } = req.params;

    const quiz = await Quiz.findOne({ courseId }).select('-questions.options.isCorrect');
    if (!quiz) {
      return res.status(404).json({
        success: false,
        message: 'No quiz found for this course.',
      });
    }

    // Get user's progress
    const progress = await UserQuizProgress.findOne({
      userId: req.user.id,
      courseId,
      quizId: quiz._id,
    });

    res.status(200).json({
      success: true,
      quiz: {
        id: quiz._id,
        title: quiz.title,
        description: quiz.description,
        questions: quiz.questions.map((q) => ({
          id: q._id,
          question: q.question,
          options: q.options.map((opt) => ({
            text: opt.text,
            // Don't send isCorrect to client
          })),
          explanation: q.explanation,
        })),
        totalQuestions: quiz.questions.length,
        passingScore: quiz.passingScore,
      },
      userProgress: progress
        ? {
            videoWatched: progress.videoWatched,
            watchPercentage: progress.watchPercentage,
            bestScore: progress.bestScore,
            passed: progress.passed,
            attempts: progress.attempts.length,
          }
        : null,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching quiz.',
      error: error.message,
    });
  }
});

// Student: Update video watch progress
router.put('/video-progress/:courseId', verifyToken, async (req, res) => {
  try {
    const { courseId } = req.params;
    const { watchDuration, totalDuration, skipped } = req.body;

    const quiz = await Quiz.findOne({ courseId });
    if (!quiz) {
      return res.status(404).json({
        success: false,
        message: 'No quiz found for this course.',
      });
    }

    const watchPercentage = totalDuration > 0 
      ? Math.round((watchDuration / totalDuration) * 100) 
      : 0;

    // Create or update progress
    let progress = await UserQuizProgress.findOne({
      userId: req.user.id,
      courseId,
      quizId: quiz._id,
    });

    if (!progress) {
      progress = new UserQuizProgress({
        userId: req.user.id,
        courseId,
        quizId: quiz._id,
      });
    }

    progress.videoWatchDuration = watchDuration;
    progress.videoTotalDuration = totalDuration;
    progress.watchPercentage = watchPercentage;
    progress.skipped = skipped || false;

    // Mark as watched if watched more than 95%
    if (watchPercentage >= 95) {
      progress.videoWatched = true;
    }

    await progress.save();

    res.status(200).json({
      success: true,
      message: 'Video progress updated.',
      progress: {
        watchPercentage: progress.watchPercentage,
        videoWatched: progress.videoWatched,
      },
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error updating video progress.',
      error: error.message,
    });
  }
});

// Student: Submit quiz answers
router.post('/submit-quiz/:courseId', verifyToken, async (req, res) => {
  try {
    const { courseId } = req.params;
    const { answers } = req.body; // Array of { questionId, selectedOptionIndex }

    if (!answers || !Array.isArray(answers)) {
      return res.status(400).json({
        success: false,
        message: 'Please provide answers array.',
      });
    }

    const quiz = await Quiz.findOne({ courseId });
    if (!quiz) {
      return res.status(404).json({
        success: false,
        message: 'No quiz found for this course.',
      });
    }

    // Check if user watched video first
    let progress = await UserQuizProgress.findOne({
      userId: req.user.id,
      courseId,
      quizId: quiz._id,
    });

    if (!progress) {
      progress = new UserQuizProgress({
        userId: req.user.id,
        courseId,
        quizId: quiz._id,
      });
    }

    // Verify video was watched (95% or more)
    if (progress.watchPercentage < 95 && !progress.videoWatched) {
      return res.status(403).json({
        success: false,
        message:
          'You must watch at least 95% of the video before taking the quiz.',
        watchPercentage: progress.watchPercentage,
      });
    }

    // Calculate score
    let correctCount = 0;
    const submittedAnswers = answers.map((answer) => {
      const question = quiz.questions.find(
        (q) => q._id.toString() === answer.questionId
      );
      if (!question) {
        return {
          questionId: answer.questionId,
          selectedOptionIndex: answer.selectedOptionIndex,
          isCorrect: false,
        };
      }

      const selectedOption = question.options[answer.selectedOptionIndex];
      const isCorrect = selectedOption && selectedOption.isCorrect;
      if (isCorrect) correctCount++;

      return {
        questionId: answer.questionId,
        selectedOptionIndex: answer.selectedOptionIndex,
        isCorrect,
      };
    });

    // Calculate percentage score
    const scorePercentage = Math.round(
      (correctCount / quiz.questions.length) * 100
    );
    const passed = scorePercentage >= quiz.passingScore;

    // Save attempt
    progress.attempts.push({
      attemptNumber: progress.attempts.length + 1,
      answers: submittedAnswers,
      score: scorePercentage,
      totalQuestions: quiz.questions.length,
      correctAnswers: correctCount,
      passed,
    });

    // Update best score and completion
    if (scorePercentage > progress.bestScore) {
      progress.bestScore = scorePercentage;
    }

    if (passed) {
      progress.passed = true;
      progress.completedAt = new Date();
    }

    await progress.save();

    // Return results with explanations
    const resultDetails = quiz.questions.map((question, idx) => {
      const userAnswer = submittedAnswers.find(
        (a) => a.questionId.toString() === question._id.toString()
      );
      return {
        questionId: question._id,
        question: question.question,
        selectedOptionIndex: userAnswer?.selectedOptionIndex,
        selectedOption: userAnswer?.selectedOptionIndex !== undefined 
          ? question.options[userAnswer.selectedOptionIndex]?.text 
          : null,
        correctOptionIndex: question.options.findIndex((o) => o.isCorrect),
        correctOption: question.options.find((o) => o.isCorrect)?.text,
        isCorrect: userAnswer?.isCorrect || false,
        explanation: question.explanation,
      };
    });

    res.status(200).json({
      success: true,
      message: passed ? 'Quiz passed!' : 'Quiz failed. Try again!',
      result: {
        score: scorePercentage,
        correctAnswers: correctCount,
        totalQuestions: quiz.questions.length,
        passed,
        passingScore: quiz.passingScore,
        attemptNumber: progress.attempts.length,
        maxAttempts: quiz.maxAttempts,
      },
      details: resultDetails,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error submitting quiz.',
      error: error.message,
    });
  }
});

// Student: Get quiz results (after submitting)
router.get('/results/:courseId', verifyToken, async (req, res) => {
  try {
    const { courseId } = req.params;

    const progress = await UserQuizProgress.findOne({
      userId: req.user.id,
      courseId,
    });

    if (!progress || progress.attempts.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'No quiz attempts found.',
      });
    }

    // Get the latest attempt
    const latestAttempt = progress.attempts[progress.attempts.length - 1];

    res.status(200).json({
      success: true,
      result: {
        score: latestAttempt.score,
        correctAnswers: latestAttempt.correctAnswers,
        totalQuestions: latestAttempt.totalQuestions,
        passed: latestAttempt.passed,
        attemptNumber: latestAttempt.attemptNumber,
        attemptedAt: latestAttempt.attemptedAt,
      },
      bestScore: progress.bestScore,
      overallPassed: progress.passed,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching results.',
      error: error.message,
    });
  }
});

module.exports = router;
