const mongoose = require('mongoose');

// Question Schema
const questionSchema = new mongoose.Schema({
  question: {
    type: String,
    required: [true, 'Please provide a question'],
  },
  options: [
    {
      text: {
        type: String,
        required: true,
      },
      isCorrect: {
        type: Boolean,
        default: false,
      },
    },
  ],
  explanation: {
    type: String,
    default: '',
  },
});

// Quiz Schema
const quizSchema = new mongoose.Schema(
  {
    courseId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Course',
      required: true,
    },
    title: {
      type: String,
      required: [true, 'Please provide a quiz title'],
    },
    description: {
      type: String,
      default: '',
    },
    questions: [questionSchema],
    passingScore: {
      type: Number,
      default: 100, // Percentage required to pass
    },
    maxAttempts: {
      type: Number,
      default: 3,
    },
    createdBy: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    createdAt: {
      type: Date,
      default: Date.now,
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model('Quiz', quizSchema);
