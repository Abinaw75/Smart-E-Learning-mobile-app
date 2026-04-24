const express = require('express');
const Session = require('../models/Session');

const router = express.Router();

// ============ POST ROUTES ============

/**
 * POST /api/sessions
 * Save a new session
 * 
 * Required fields in body:
 * - userId (ObjectId)
 * - courseId (ObjectId)
 * - department (String)
 * - videoPlaybackTime (Number)
 * - videoTotalTime (Number)
 * - completionStatus (String)
 */
router.post('/', async (req, res) => {
  try {
    const {
      userId,
      courseId,
      department,
      videoPlaybackTime,
      videoTotalTime,
      completionStatus,
    } = req.body;

    // Validation
    if (!userId || !courseId || !department) {
      return res.status(400).json({
        success: false,
        message: 'Required fields missing: userId, courseId, department',
      });
    }

    // Validate department
    const validDepartments = ['CSE', 'IT', 'AIDS', 'EEE', 'ECE', 'MECH', 'CIVIL'];
    if (!validDepartments.includes(department)) {
      return res.status(400).json({
        success: false,
        message: `Invalid department. Must be one of: ${validDepartments.join(', ')}`,
      });
    }

    // Calculate playback percentage
    const playbackPercentage =
      videoTotalTime && videoTotalTime > 0
        ? Math.round((videoPlaybackTime / videoTotalTime) * 100)
        : 0;

    // Create new session
    const newSession = new Session({
      userId,
      courseId,
      department,
      sessionStartTime: new Date(),
      sessionEndTime: null,
      videoPlaybackTime: videoPlaybackTime || 0,
      videoTotalTime: videoTotalTime || 0,
      playbackPercentage,
      completionStatus: completionStatus || 'Started',
    });

    // Save to database
    const savedSession = await newSession.save();

    console.log(`✓ Session created: ${savedSession._id}`);

    res.status(201).json({
      success: true,
      message: 'Session saved successfully',
      session: savedSession,
    });
  } catch (error) {
    console.error('Error saving session:', error.message);
    res.status(500).json({
      success: false,
      message: 'Error saving session',
      error: error.message,
    });
  }
});

// ============ GET ROUTES ============

/**
 * GET /api/sessions/:userId
 * Get all sessions for a specific user
 * 
 * Path Parameters:
 * - userId (ObjectId)
 */
router.get('/:userId', async (req, res) => {
  try {
    const { userId } = req.params;

    // Validation
    if (!userId) {
      return res.status(400).json({
        success: false,
        message: 'userId is required',
      });
    }

    // Find all sessions for the user
    const sessions = await Session.find({ userId })
      .populate('courseId', 'title department youtubeUrl instructor')
      .sort({ sessionStartTime: -1 }); // Most recent first

    // Return response
    res.status(200).json({
      success: true,
      message: `Found ${sessions.length} sessions for user ${userId}`,
      count: sessions.length,
      sessions,
    });
  } catch (error) {
    console.error('Error fetching sessions:', error.message);
    res.status(500).json({
      success: false,
      message: 'Error fetching sessions',
      error: error.message,
    });
  }
});

/**
 * GET /api/sessions/:userId/:courseId
 * Get all sessions for a user in a specific course
 */
router.get('/:userId/:courseId', async (req, res) => {
  try {
    const { userId, courseId } = req.params;

    if (!userId || !courseId) {
      return res.status(400).json({
        success: false,
        message: 'userId and courseId are required',
      });
    }

    const sessions = await Session.find({ userId, courseId }).sort({
      sessionStartTime: -1,
    });

    res.status(200).json({
      success: true,
      message: `Found ${sessions.length} sessions`,
      count: sessions.length,
      sessions,
    });
  } catch (error) {
    console.error('Error fetching sessions:', error.message);
    res.status(500).json({
      success: false,
      message: 'Error fetching sessions',
      error: error.message,
    });
  }
});

/**
 * GET /api/sessions
 * Get all sessions (Admin only)
 * 
 * Query parameters:
 * - limit (Number) - Default: 10
 * - skip (Number) - Default: 0
 * - department (String) - Optional filter
 * - completionStatus (String) - Optional filter
 */
router.get('/', async (req, res) => {
  try {
    const { limit = 10, skip = 0, department, completionStatus } = req.query;

    // Build filter object
    const filter = {};
    if (department) filter.department = department;
    if (completionStatus) filter.completionStatus = completionStatus;

    // Find sessions
    const sessions = await Session.find(filter)
      .limit(parseInt(limit))
      .skip(parseInt(skip))
      .sort({ sessionStartTime: -1 });

    // Get total count
    const totalCount = await Session.countDocuments(filter);

    res.status(200).json({
      success: true,
      message: 'Sessions retrieved successfully',
      totalCount,
      returnedCount: sessions.length,
      limit: parseInt(limit),
      skip: parseInt(skip),
      sessions,
    });
  } catch (error) {
    console.error('Error fetching sessions:', error.message);
    res.status(500).json({
      success: false,
      message: 'Error fetching sessions',
      error: error.message,
    });
  }
});

// ============ UPDATE ROUTES ============

/**
 * PUT /api/sessions/:sessionId
 * Update an existing session
 */
router.put('/:sessionId', async (req, res) => {
  try {
    const { sessionId } = req.params;
    const {
      videoPlaybackTime,
      videoTotalTime,
      completionStatus,
      sessionEndTime,
    } = req.body;

    // Find session
    const session = await Session.findById(sessionId);
    if (!session) {
      return res.status(404).json({
        success: false,
        message: 'Session not found',
      });
    }

    // Update fields if provided
    if (videoPlaybackTime !== undefined) {
      session.videoPlaybackTime = videoPlaybackTime;
    }

    if (videoTotalTime !== undefined) {
      session.videoTotalTime = videoTotalTime;
    }

    // Recalculate playback percentage
    if (
      session.videoPlaybackTime !== undefined &&
      session.videoTotalTime !== undefined
    ) {
      session.playbackPercentage = Math.round(
        (session.videoPlaybackTime / session.videoTotalTime) * 100
      );
    }

    if (completionStatus) {
      session.completionStatus = completionStatus;
    }

    if (sessionEndTime) {
      session.sessionEndTime = new Date(sessionEndTime);
    }

    // Save updated session
    const updatedSession = await session.save();

    console.log(`✓ Session updated: ${sessionId}`);

    res.status(200).json({
      success: true,
      message: 'Session updated successfully',
      session: updatedSession,
    });
  } catch (error) {
    console.error('Error updating session:', error.message);
    res.status(500).json({
      success: false,
      message: 'Error updating session',
      error: error.message,
    });
  }
});

// ============ DELETE ROUTES ============

/**
 * DELETE /api/sessions/:sessionId
 * Delete a session
 */
router.delete('/:sessionId', async (req, res) => {
  try {
    const { sessionId } = req.params;

    const deletedSession = await Session.findByIdAndDelete(sessionId);

    if (!deletedSession) {
      return res.status(404).json({
        success: false,
        message: 'Session not found',
      });
    }

    console.log(`✓ Session deleted: ${sessionId}`);

    res.status(200).json({
      success: true,
      message: 'Session deleted successfully',
      session: deletedSession,
    });
  } catch (error) {
    console.error('Error deleting session:', error.message);
    res.status(500).json({
      success: false,
      message: 'Error deleting session',
      error: error.message,
    });
  }
});

module.exports = router;
