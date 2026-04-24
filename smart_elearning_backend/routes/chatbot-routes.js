/**
 * Video Student Chatbot API Routes
 * 
 * Endpoints:
 * POST /api/chatbot/ask-question - Ask a question about a video
 * GET /api/chatbot/history/:courseId - Get chat history for a video
 */

const express = require('express');
const { admin, db } = require('../config/firebase');
const { getAIResponseForVideoQuestion, isRelevantQuestion } = require('../services/chatbot-service');
const { authenticate } = require('../middleware/auth');

const router = express.Router();

/**
 * POST /api/chatbot/ask-question
 * Get AI response to a student question about a video
 * 
 * Request body:
 * {
 *   courseId: string,
 *   videoTitle: string,
 *   videoDescription: string,
 *   question: string,
 *   chatHistory: Array<{ role: string, content: string }>
 * }
 */
router.post('/ask-question', authenticate, async (req, res) => {
  try {
    const { courseId, videoTitle, videoDescription, question, chatHistory = [] } = req.body;
    const userId = req.user.uid;

    // Validate input
    if (!courseId || !videoTitle || !question) {
      return res.status(400).json({
        success: false,
        message: 'Missing required fields: courseId, videoTitle, question',
      });
    }

    // Validate question length
    if (question.trim().length < 3) {
      return res.status(400).json({
        success: false,
        message: 'Question must be at least 3 characters long',
      });
    }

    if (question.trim().length > 500) {
      return res.status(400).json({
        success: false,
        message: 'Question cannot exceed 500 characters',
      });
    }

    console.log(`💬 Processing question from user ${userId} for course ${courseId}`);
    console.log(`📝 Question: ${question}`);

    // Check if question is relevant
    if (!isRelevantQuestion(question)) {
      console.log('⚠️ Question may not be relevant to learning');
      // Don't block, just log
    }

    // Get AI response
    const aiResponse = await getAIResponseForVideoQuestion(
      videoTitle,
      videoDescription,
      question,
      chatHistory
    );

    // Store chat message in Firestore for history
    await db
      .collection('users')
      .doc(userId)
      .collection('chat_history')
      .add({
        courseId: courseId,
        videoTitle: videoTitle,
        userQuestion: question,
        aiResponse: aiResponse,
        timestamp: admin.firestore.FieldValue.serverTimestamp(),
        isHelpful: null, // Will be updated later if user rates it
      });

    console.log(`✓ Response generated and stored`);

    return res.status(200).json({
      success: true,
      message: 'Response generated successfully',
      response: aiResponse,
      timestamp: new Date().toISOString(),
    });
  } catch (error) {
    console.error('❌ Error in chatbot endpoint:', error);
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to process question',
    });
  }
});

/**
 * GET /api/chatbot/history/:courseId
 * Get chat history for a specific course/video
 */
router.get('/history/:courseId', authenticate, async (req, res) => {
  try {
    const { courseId } = req.params;
    const userId = req.user.uid;

    console.log(`📖 Fetching chat history for user ${userId}, course ${courseId}`);

    const snapshot = await db
      .collection('users')
      .doc(userId)
      .collection('chat_history')
      .where('courseId', '==', courseId)
      .orderBy('timestamp', 'desc')
      .limit(50)
      .get();

    const chatHistory = snapshot.docs.map((doc) => ({
      id: doc.id,
      ...doc.data(),
      timestamp: doc.data().timestamp?.toDate?.() || new Date(),
    }));

    console.log(`✓ Retrieved ${chatHistory.length} messages`);

    return res.status(200).json({
      success: true,
      message: 'Chat history retrieved successfully',
      history: chatHistory,
    });
  } catch (error) {
    console.error('❌ Error fetching chat history:', error);
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to retrieve chat history',
    });
  }
});

/**
 * POST /api/chatbot/rate-response/:messageId
 * Rate the helpfulness of an AI response (optional feature)
 */
router.post('/rate-response/:messageId', authenticate, async (req, res) => {
  try {
    const { messageId } = req.params;
    const { isHelpful } = req.body;
    const userId = req.user.uid;

    if (typeof isHelpful !== 'boolean') {
      return res.status(400).json({
        success: false,
        message: 'isHelpful must be a boolean',
      });
    }

    console.log(`⭐ Rating message ${messageId} as helpful=${isHelpful}`);

    await db
      .collection('users')
      .doc(userId)
      .collection('chat_history')
      .doc(messageId)
      .update({
        isHelpful: isHelpful,
        ratedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

    return res.status(200).json({
      success: true,
      message: 'Response rated successfully',
    });
  } catch (error) {
    console.error('❌ Error rating response:', error);
    return res.status(500).json({
      success: false,
      message: error.message || 'Failed to rate response',
    });
  }
});

module.exports = router;
