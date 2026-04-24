const mongoose = require('mongoose');

// User Quiz Progress Schema - tracks quiz attempts and video watch progress
const userQuizProgressSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    courseId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Course',
      required: true,
    },
    quizId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Quiz',
      required: true,
    },
    // Video watching tracking
    videoWatched: {
      type: Boolean,
      default: false,
    },
    videoWatchDuration: {
      type: Number, // in seconds
      default: 0,
    },
    videoTotalDuration: {
      type: Number, // in seconds
      default: 0,
    },
    watchPercentage: {
      type: Number, // 0-100
      default: 0,
    },
    skipped: {
      type: Boolean,
      default: false,
    },
    
    // Quiz attempts
    attempts: [
      {
        attemptNumber: Number,
        answers: [
          {
            questionId: mongoose.Schema.Types.ObjectId,
            selectedOptionIndex: Number,
            isCorrect: Boolean,
          },
        ],
        score: Number, // Percentage (0-100)
        totalQuestions: Number,
        correctAnswers: Number,
        passed: Boolean,
        attemptedAt: {
          type: Date,
          default: Date.now,
        },
      },
    ],
    
    // Overall progress
    bestScore: {
      type: Number,
      default: 0,
    },
    passed: {
      type: Boolean,
      default: false,
    },
    completedAt: Date,
    
    createdAt: {
      type: Date,
      default: Date.now,
    },
  },
  { timestamps: true }
);

// Index for efficient queries
userQuizProgressSchema.index({ userId: 1, courseId: 1 });
userQuizProgressSchema.index({ userId: 1, quizId: 1 });

module.exports = mongoose.model('UserQuizProgress', userQuizProgressSchema);
