const express = require('express');
const cors = require('cors');
const dotenv = require('dotenv');

// Load environment variables
dotenv.config();

// Import Firebase config
const { db, auth } = require('./config/firebase');

// Import routes
const authRoutes = require('./routes/authRoutes');
const courseRoutes = require('./routes/courseRoutes');
const quizRoutes = require('./routes/quizRoutes');
const quizInitRoutes = require('./routes/quizInitializationRoutes');
const progressRoutes = require('./routes/progressRoutes');
const sessionRoutes = require('./routes/sessionRoutes');
const videoRoutes = require('./routes/videoRoutes');
const studyMaterialRoutes = require('./routes/studyMaterialRoutes');
const courseSessionRoutes = require('./routes/courseSessionRoutes');
// Chatbot routes temporarily disabled due to missing OpenAI API key
// const chatbotRoutes = require('./routes/chatbot-routes');

// Create Express app
const app = express();

// Middleware
app.use(cors()); // Enable CORS for all routes
app.use(express.json()); // Parse JSON bodies
app.use(express.urlencoded({ extended: true })); // Parse URL-encoded bodies

// Firebase Connection Check
const initializeFirebase = async () => {
  try {
    // Test Firestore connection
    await db.collection('_test').limit(1).get();
    console.log('✓ Firebase Firestore connected successfully');
  } catch (error) {
    console.error('✗ Firebase connection failed:', error.message);
    process.exit(1);
  }
};

// Initialize Firebase
initializeFirebase();

// API Routes
app.use('/api/auth', authRoutes);
app.use('/api/courses', courseRoutes);
app.use('/api/quiz', quizRoutes);
app.use('/api/quiz-init', quizInitRoutes);
app.use('/api', progressRoutes);
app.use('/api/sessions', sessionRoutes);
app.use('/api/videos', videoRoutes);
app.use('/api', studyMaterialRoutes);
app.use('/api/course-sessions', courseSessionRoutes);
// Chatbot routes temporarily disabled due to missing OpenAI API key
// app.use('/api/chatbot', chatbotRoutes);

// Root route
app.get('/', (req, res) => {
  res.json({
    message: 'Smart E-Learning App Backend API',
    version: '1.0.0',
    endpoints: {
      auth: '/api/auth',
      courses: '/api/courses',
    },
  });
});

// 404 Error handling
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'Route not found.',
  });
});

// Global error handling middleware
app.use((err, req, res, next) => {
  console.error('Error:', err);

  res.status(err.status || 500).json({
    success: false,
    message: err.message || 'Internal server error.',
    error: process.env.NODE_ENV === 'development' ? err : {},
  });
});

// Start server
const PORT = process.env.PORT || 5000;
app.listen(PORT, () => {
  console.log(`\n🚀 Server running on http://localhost:${PORT}`);
  console.log(`📚 API Base URL: http://localhost:${PORT}/api\n`);
});

module.exports = app;
