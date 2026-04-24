const express = require('express');
const admin = require('firebase-admin');

const router = express.Router();
const db = admin.firestore();

// ============== COURSE SESSIONS API ==============

// POST: Create a new course session with videos
router.post('/sessions', async (req, res) => {
  try {
    const {
      name,
      description,
      department,
      numberOfVideos,
      videos,
    } = req.body;

    // Validate required fields
    if (!name || !department || !videos || videos.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Missing required fields: name, department, videos',
      });
    }

    if (videos.length !== parseInt(numberOfVideos || 0)) {
      return res.status(400).json({
        success: false,
        message: `Video count mismatch: expected ${numberOfVideos}, got ${videos.length}`,
      });
    }

    // Create session document
    const sessionRef = await db.collection('course_sessions').add({
      name,
      description: description || '',
      department,
      numberOfVideos: videos.length,
      videoCount: videos.length,
      videos: videos.map((video, index) => ({
        sequenceNumber: index + 1,
        title: video.title || '',
        videoUrl: video.url || '',
        duration: video.duration || 0,
        platform: video.platform || 'YouTube',
        uploadedAt: admin.firestore.FieldValue.serverTimestamp(),
      })),
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      isActive: true,
      viewCount: 0,
    });

    console.log('✅ Course session created:', sessionRef.id);

    res.status(201).json({
      success: true,
      message: `Session "${name}" created with ${videos.length} video(s)`,
      sessionId: sessionRef.id,
      data: {
        id: sessionRef.id,
        name,
        department,
        videoCount: videos.length,
      },
    });
  } catch (error) {
    console.error('❌ Error creating session:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to create session',
      error: error.message,
    });
  }
});

// GET: Fetch all course sessions
router.get('/sessions', async (req, res) => {
  try {
    const department = req.query.department;

    let query = db.collection('course_sessions');

    if (department) {
      query = query.where('department', '==', department);
    }

    const snapshot = await query.orderBy('createdAt', 'desc').get();

    if (snapshot.empty) {
      return res.status(200).json({
        success: true,
        message: 'No sessions found',
        sessions: [],
      });
    }

    const sessions = [];
    snapshot.forEach((doc) => {
      sessions.push({
        id: doc.id,
        ...doc.data(),
      });
    });

    res.status(200).json({
      success: true,
      message: `Found ${sessions.length} session(s)`,
      sessions,
    });
  } catch (error) {
    console.error('❌ Error fetching sessions:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch sessions',
      error: error.message,
    });
  }
});

// GET: Fetch single session by ID
router.get('/sessions/:sessionId', async (req, res) => {
  try {
    const { sessionId } = req.params;

    const doc = await db.collection('course_sessions').doc(sessionId).get();

    if (!doc.exists) {
      return res.status(404).json({
        success: false,
        message: 'Session not found',
      });
    }

    res.status(200).json({
      success: true,
      session: {
        id: doc.id,
        ...doc.data(),
      },
    });
  } catch (error) {
    console.error('❌ Error fetching session:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to fetch session',
      error: error.message,
    });
  }
});

// PUT: Update course session
router.put('/sessions/:sessionId', async (req, res) => {
  try {
    const { sessionId } = req.params;
    const { name, description, department, videos } = req.body;

    const updateData = {};

    if (name) updateData.name = name;
    if (description) updateData.description = description;
    if (department) updateData.department = department;
    if (videos && videos.length > 0) {
      updateData.videos = videos.map((video, index) => ({
        sequenceNumber: index + 1,
        title: video.title || '',
        videoUrl: video.url || '',
        duration: video.duration || 0,
        platform: video.platform || 'YouTube',
      }));
      updateData.numberOfVideos = videos.length;
      updateData.videoCount = videos.length;
    }

    updateData.updatedAt = admin.firestore.FieldValue.serverTimestamp();

    if (Object.keys(updateData).length === 1) {
      return res.status(400).json({
        success: false,
        message: 'No fields to update',
      });
    }

    await db.collection('course_sessions').doc(sessionId).update(updateData);

    console.log('✅ Session updated:', sessionId);

    res.status(200).json({
      success: true,
      message: 'Session updated successfully',
      sessionId,
    });
  } catch (error) {
    console.error('❌ Error updating session:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to update session',
      error: error.message,
    });
  }
});

// DELETE: Delete course session
router.delete('/sessions/:sessionId', async (req, res) => {
  try {
    const { sessionId } = req.params;

    await db.collection('course_sessions').doc(sessionId).delete();

    console.log('✅ Session deleted:', sessionId);

    res.status(200).json({
      success: true,
      message: 'Session deleted successfully',
    });
  } catch (error) {
    console.error('❌ Error deleting session:', error);
    res.status(500).json({
      success: false,
      message: 'Failed to delete session',
      error: error.message,
    });
  }
});

module.exports = router;
