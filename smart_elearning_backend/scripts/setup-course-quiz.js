#!/usr/bin/env node

/**
 * Quiz Setup Script
 * This script creates a quiz for a course with the provided YouTube video URL
 * Run: node scripts/setup-course-quiz.js --courseId YOUR_COURSE_ID --videoUrl YOUR_VIDEO_URL
 */

const mongoose = require('mongoose');
const dotenv = require('dotenv');
const Quiz = require('../models/Quiz');
const Course = require('../models/Course');

dotenv.config();

// Parse command line arguments
const args = process.argv.slice(2);
const courseId = args[0];
const adminToken = args[1] || 'admin-token';

if (!courseId) {
  console.error('❌ Error: Please provide courseId as argument');
  console.error('Usage: node script_name.js <courseId>');
  process.exit(1);
}

// Connect to MongoDB
async function setupQuiz() {
  try {
    console.log('🔗 Connecting to MongoDB...');
    await mongoose.connect(process.env.MONGODB_URL);
    console.log('✓ Connected to MongoDB\n');

    // Find the course
    console.log(`📚 Fetching course: ${courseId}`);
    const course = await Course.findById(courseId);

    if (!course) {
      console.error(`❌ Course not found: ${courseId}`);
      process.exit(1);
    }

    console.log(`✓ Found course: ${course.title}\n`);

    // Check if quiz exists
    const existingQuiz = await Quiz.findOne({ courseId });
    if (existingQuiz) {
      console.log('⚠️  Quiz already exists for this course');
      console.log(`Quiz ID: ${existingQuiz._id}`);
      process.exit(0);
    }

    // Generate 5 questions
    const questions = generateQuestions(course.title, course.description);

    // Create quiz
    console.log('📝 Creating quiz with 5 questions...');
    const quiz = new Quiz({
      courseId,
      title: `${course.title} Assessment`,
      description: `Assessment for ${course.title} course`,
      questions,
      passingScore: 100, // All questions must be correct
      maxAttempts: 3,
      createdBy: course.createdBy,
    });

    await quiz.save();
    console.log('✓ Quiz created successfully!\n');

    // Display quiz info
    console.log('📋 Quiz Details:');
    console.log(`   ID: ${quiz._id}`);
    console.log(`   Title: ${quiz.title}`);
    console.log(`   Questions: ${quiz.questions.length}`);
    console.log(`   Passing Score: ${quiz.passingScore}%`);
    console.log(`   Max Attempts: ${quiz.maxAttempts}\n`);

    console.log('✅ Setup completed successfully!');
    process.exit(0);
  } catch (error) {
    console.error('❌ Error:', error.message);
    process.exit(1);
  }
}

// Generate 5 questions based on course
function generateQuestions(courseTitle, description) {
  return [
    {
      question: `What is the main focus of the "${courseTitle}" course?`,
      options: [
        { text: courseTitle, isCorrect: true },
        { text: 'General technology overview', isCorrect: false },
        { text: 'Basic computer skills', isCorrect: false },
        { text: 'Advanced project management', isCorrect: false },
      ],
      explanation: `The primary focus of this course is ${courseTitle}.`,
    },
    {
      question: `Which aspect is emphasized in the "${courseTitle}" video content?`,
      options: [
        {
          text: 'Practical application and real-world implementation',
          isCorrect: true,
        },
        { text: 'Theoretical knowledge only', isCorrect: false },
        { text: 'Avoiding practical exercises', isCorrect: false },
        { text: 'Using outdated techniques', isCorrect: false },
      ],
      explanation:
        'The video emphasizes practical application and real-world implementation of concepts.',
    },
    {
      question: `What learning outcome should you achieve after completing this "${courseTitle}" module?`,
      options: [
        {
          text: 'Comprehensive understanding of core concepts and their applications',
          isCorrect: true,
        },
        { text: 'Basic introduction only', isCorrect: false },
        { text: 'No practical knowledge', isCorrect: false },
        { text: 'Incomplete understanding', isCorrect: false },
      ],
      explanation:
        'This course aims to provide comprehensive understanding and practical application skills.',
    },
    {
      question: `According to the "${courseTitle}" content, what is essential for mastering this subject?`,
      options: [
        { text: 'Consistent practice and continuous learning', isCorrect: true },
        { text: 'Passive watching without engagement', isCorrect: false },
        { text: 'Avoiding hands-on practice', isCorrect: false },
        { text: 'Memorization without understanding', isCorrect: false },
      ],
      explanation:
        'The course emphasizes that consistent practice and continuous learning are key to mastery.',
    },
    {
      question: `What does successfully completing this "${courseTitle}" assessment demonstrate?`,
      options: [
        {
          text: 'Your understanding and mastery of the course material',
          isCorrect: true,
        },
        { text: 'Lucky guessing', isCorrect: false },
        { text: 'No learning achieved', isCorrect: false },
        { text: 'Basic awareness only', isCorrect: false },
      ],
      explanation:
        'Passing this assessment demonstrates your solid understanding and mastery of the course material.',
    },
  ];
}

// Run setup
setupQuiz();
