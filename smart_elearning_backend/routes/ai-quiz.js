/**
 * AI Quiz Generation API Routes
 * 
 * Endpoints:
 * POST /api/quiz/generate - Generate quiz from video transcript
 * GET /api/quiz/:courseId/:lessonId - Get existing quiz
 * POST /api/quiz/:quizId/submit - Submit quiz answers and get score
 */

const express = require('express');
const { admin, db } = require('../config/firebase-admin');
const { generateQuizFromTranscript, extractYouTubeTranscript } = require('../services/ai-service');
const { authenticate } = require('../middleware/auth');

const router = express.Router();

/**
 * POST /api/quiz/generate
 * Generate a quiz from a YouTube video
 * 
 * Request body:
 * {
 *   courseId: string,
 *   lessonId: string,
 *   videoUrl: string,
 *   lessonTitle: string,
 *   lessonDescription: string
 * }
 */
router.post('/generate', authenticate, async (req, res) => {
  try {
    const { courseId, lessonId, videoUrl, lessonTitle, lessonDescription } = req.body;

    // Validate input
    if (!courseId || !lessonId || !videoUrl) {
      return res.status(400).json({
        success: false,
        message: 'Missing required fields: courseId, lessonId, videoUrl',
      });
    }

    console.log(`🎬 Generating quiz for lesson: ${lessonTitle}`);

    // Step 1: Check if quiz already exists
    const existingQuiz = await db
      .collection('courses')
      .doc(courseId)
      .collection('lessons')
      .doc(lessonId)
      .collection('quizzes')
      .limit(1)
      .get();

    if (!existingQuiz.empty) {
      console.log('✓ Quiz already exists');
      const quizDoc = existingQuiz.docs[0];
      return res.status(200).json({
        success: true,
        message: 'Quiz already exists',
        quizId: quizDoc.id,
        quiz: quizDoc.data(),
      });
    }

    // Step 2: Extract transcript from YouTube video
    console.log(`📝 Extracting transcript from: ${videoUrl}`);
    const transcript = await extractYouTubeTranscript(videoUrl);

    if (!transcript) {
      return res.status(400).json({
        success: false,
        message: 'Failed to extract transcript from video. Video may not have captions.',
      });
    }

    console.log(`✓ Transcript extracted (${transcript.length} characters)`);

    // Step 3: Generate quiz questions using AI
    console.log('🤖 Generating quiz questions with AI...');
    const quizData = await generateQuizFromTranscript(
      transcript,
      lessonTitle,
      lessonDescription
    );

    if (!quizData || !quizData.questions) {
      return res.status(500).json({
        success: false,
        message: 'Failed to generate quiz questions',
      });
    }

    console.log(`✓ Generated ${quizData.questions.length} questions`);

    // Step 4: Store quiz in Firestore
    const quizRef = db
      .collection('courses')
      .doc(courseId)
      .collection('lessons')
      .doc(lessonId)
      .collection('quizzes')
      .doc();

    const quizPayload = {
      quizId: quizRef.id,
      courseId,
      lessonId,
      lessonTitle,
      videoUrl,
      transcript: transcript.substring(0, 1000), // Store first 1000 chars as reference
      questions: quizData.questions,
      totalQuestions: quizData.questions.length,
      difficulty: quizData.difficulty || 'beginner',
      estimatedTime: quizData.estimatedTime || '5-10 minutes',
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      status: 'published',
    };

    await quizRef.set(quizPayload);

    console.log(`✅ Quiz stored with ID: ${quizRef.id}`);

    // Step 5: Also store in simplified structure for quick access
    await db
      .collection('courses')
      .doc(courseId)
      .collection('lessons')
      .doc(lessonId)
      .update({
        hasQuiz: true,
        quizId: quizRef.id,
        quizGeneratedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

    res.status(201).json({
      success: true,
      message: 'Quiz generated successfully',
      quizId: quizRef.id,
      quiz: {
        totalQuestions: quizData.questions.length,
        difficulty: quizData.difficulty,
        estimatedTime: quizData.estimatedTime,
        questions: quizData.questions.map((q) => ({
          id: q.id,
          question: q.question,
          options: q.options,
          // Don't send correct answer to frontend initially
        })),
      },
    });
  } catch (error) {
    console.error('❌ Error generating quiz:', error);
    res.status(500).json({
      success: false,
      message: 'Error generating quiz',
      error: error.message,
    });
  }
});

/**
 * GET /api/quiz/:courseId/:lessonId
 * Retrieve an existing quiz
 */
router.get('/:courseId/:lessonId', authenticate, async (req, res) => {
  try {
    const { courseId, lessonId } = req.params;

    const quizSnapshot = await db
      .collection('courses')
      .doc(courseId)
      .collection('lessons')
      .doc(lessonId)
      .collection('quizzes')
      .limit(1)
      .get();

    if (quizSnapshot.empty) {
      return res.status(404).json({
        success: false,
        message: 'No quiz found for this lesson',
      });
    }

    const quizDoc = quizSnapshot.docs[0];
    const quizData = quizDoc.data();

    res.status(200).json({
      success: true,
      quizId: quizDoc.id,
      quiz: {
        totalQuestions: quizData.totalQuestions,
        difficulty: quizData.difficulty,
        estimatedTime: quizData.estimatedTime,
        questions: quizData.questions.map((q) => ({
          id: q.id,
          question: q.question,
          options: q.options,
        })),
      },
    });
  } catch (error) {
    console.error('❌ Error retrieving quiz:', error);
    res.status(500).json({
      success: false,
      message: 'Error retrieving quiz',
      error: error.message,
    });
  }
});

/**
 * POST /api/quiz/:quizId/submit
 * Submit quiz answers and calculate score
 * 
 * Request body:
 * {
 *   courseId: string,
 *   lessonId: string,
 *   answers: {
 *     [questionId]: selectedOption
 *   }
 * }
 */
router.post('/:courseId/:lessonId/submit', authenticate, async (req, res) => {
  try {
    const { courseId, lessonId } = req.params;
    const { answers } = req.body;
    const userId = req.user.uid;

    if (!answers || typeof answers !== 'object') {
      return res.status(400).json({
        success: false,
        message: 'answers object is required',
      });
    }

    // Get the quiz
    const quizSnapshot = await db
      .collection('courses')
      .doc(courseId)
      .collection('lessons')
      .doc(lessonId)
      .collection('quizzes')
      .limit(1)
      .get();

    if (quizSnapshot.empty) {
      return res.status(404).json({
        success: false,
        message: 'Quiz not found',
      });
    }

    const quizDoc = quizSnapshot.docs[0];
    const quizData = quizDoc.data();

    // Calculate score
    let correctCount = 0;
    const detailedResults = [];

    for (const question of quizData.questions) {
      const userAnswer = answers[question.id];
      const isCorrect = userAnswer === question.correctAnswer;

      if (isCorrect) {
        correctCount++;
      }

      detailedResults.push({
        questionId: question.id,
        question: question.question,
        userAnswer,
        correctAnswer: question.correctAnswer,
        isCorrect,
        explanation: question.explanation || 'No explanation provided',
      });
    }

    const totalQuestions = quizData.questions.length;
    const scorePercentage = (correctCount / totalQuestions) * 100;
    const passed = scorePercentage >= 70; // 70% is passing score

    // Save submission to Firestore
    const submissionRef = db
      .collection('users')
      .doc(userId)
      .collection('quizSubmissions')
      .doc();

    const submissionData = {
      submissionId: submissionRef.id,
      courseId,
      lessonId,
      quizId: quizDoc.id,
      userId,
      totalQuestions,
      correctAnswers: correctCount,
      scorePercentage,
      passed,
      submittedAt: admin.firestore.FieldValue.serverTimestamp(),
      detailedResults,
    };

    await submissionRef.set(submissionData);

    console.log(`✅ Quiz submitted - Score: ${scorePercentage.toFixed(1)}%`);

    res.status(200).json({
      success: true,
      message: 'Quiz submitted successfully',
      score: {
        totalQuestions,
        correctAnswers: correctCount,
        scorePercentage: scorePercentage.toFixed(1),
        passed,
        status: passed ? 'PASSED' : 'FAILED',
      },
      detailedResults,
    });
  } catch (error) {
    console.error('❌ Error submitting quiz:', error);
    res.status(500).json({
      success: false,
      message: 'Error submitting quiz',
      error: error.message,
    });
  }
});

/**
 * GET /api/quiz/:courseId/:lessonId/results
 * Get user's quiz submission results
 */
router.get('/:courseId/:lessonId/results', authenticate, async (req, res) => {
  try {
    const { courseId, lessonId } = req.params;
    const userId = req.user.uid;

    const submissionSnapshot = await db
      .collection('users')
      .doc(userId)
      .collection('quizSubmissions')
      .where('courseId', '==', courseId)
      .where('lessonId', '==', lessonId)
      .orderBy('submittedAt', 'desc')
      .limit(1)
      .get();

    if (submissionSnapshot.empty) {
      return res.status(404).json({
        success: false,
        message: 'No quiz submission found',
      });
    }

    const submissionDoc = submissionSnapshot.docs[0];
    res.status(200).json({
      success: true,
      submission: submissionDoc.data(),
    });
  } catch (error) {
    console.error('❌ Error retrieving results:', error);
    res.status(500).json({
      success: false,
      message: 'Error retrieving results',
      error: error.message,
    });
  }
});

module.exports = router;
