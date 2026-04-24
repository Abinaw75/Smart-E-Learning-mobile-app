const express = require('express');
const { db } = require('../config/firebase');
const { verifyToken } = require('../middleware/auth');

const router = express.Router();

// Student: Start a new learning session
router.post('/start-session', verifyToken, async (req, res) => {
  try {
    const { courseId, department } = req.body;

    // Validation
    if (!courseId || !department) {
      return res.status(400).json({
        success: false,
        message: 'Please provide courseId and department',
      });
    }

    // Verify course exists
    const course = await Course.findById(courseId);
    if (!course) {
      return res.status(404).json({
        success: false,
        message: 'Course not found',
      });
    }

    // Check if course belongs to the specified department
    if (course.department !== department) {
      return res.status(400).json({
        success: false,
        message: `Course does not belong to ${department} department`,
      });
    }

    // Create new session
    const session = new Session({
      userId: req.user.id,
      courseId,
      department,
      sessionStartTime: new Date(),
      completionStatus: 'Started',
      isActive: true,
      deviceInfo: {
        browser: req.headers['user-agent'],
      },
      ipAddress: req.ip,
    });

    await session.save();

    res.status(201).json({
      success: true,
      message: 'Session started successfully',
      session,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error starting session',
      error: error.message,
    });
  }
});

// Student: Update session progress (video playback tracking)
router.put('/update-session/:sessionId', verifyToken, async (req, res) => {
  try {
    const { sessionId } = req.params;
    const {
      videoPlaybackTime,
      videoTotalTime,
      action,
      contentViewed,
      actionDetails,
    } = req.body;

    // Find session and verify ownership
    const session = await Session.findById(sessionId);
    if (!session) {
      return res.status(404).json({
        success: false,
        message: 'Session not found',
      });
    }

    if (session.userId.toString() !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Not authorized to update this session',
      });
    }

    // Update playback metrics
    if (videoPlaybackTime !== undefined && videoTotalTime !== undefined) {
      session.videoPlaybackTime = videoPlaybackTime;
      session.videoTotalTime = videoTotalTime;
      session.playbackPercentage = Math.round(
        (videoPlaybackTime / videoTotalTime) * 100
      );
      session.contentViewed = contentViewed || true;
      session.completionStatus = session.playbackPercentage >= 80 ? 'Completed' : 'InProgress';
    }

    // Record user interaction
    if (action) {
      session.interactions.push({
        action,
        timestamp: new Date(),
        details: actionDetails || {},
      });
    }

    // Update engagement score based on interactions
    const interactionCount = session.interactions.length;
    const watchPercentage = session.playbackPercentage;
    session.engagementScore = Math.min(100, Math.round(
      (watchPercentage * 0.7) + (Math.min(interactionCount * 5, 30))
    ));

    await session.save();

    res.status(200).json({
      success: true,
      message: 'Session updated successfully',
      session,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error updating session',
      error: error.message,
    });
  }
});

// Student: End a learning session
router.put('/end-session/:sessionId', verifyToken, async (req, res) => {
  try {
    const { sessionId } = req.params;

    // Find session and verify ownership
    const session = await Session.findById(sessionId);
    if (!session) {
      return res.status(404).json({
        success: false,
        message: 'Session not found',
      });
    }

    if (session.userId.toString() !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Not authorized to end this session',
      });
    }

    // Update session end time and metrics
    const sessionEndTime = new Date();
    session.sessionEndTime = sessionEndTime;
    session.isActive = false;
    
    const durationMs = sessionEndTime - session.sessionStartTime;
    session.sessionDuration = Math.round(durationMs / 1000);

    // Finalize completion status
    if (session.playbackPercentage >= 80) {
      session.completionStatus = 'Completed';
    } else if (session.playbackPercentage === 0) {
      session.completionStatus = 'Abandoned';
    }

    await session.save();

    res.status(200).json({
      success: true,
      message: 'Session ended successfully',
      sessionSummary: {
        sessionId: session._id,
        duration: session.sessionDuration,
        completionStatus: session.completionStatus,
        engagementScore: session.engagementScore,
        videoWatchPercentage: session.playbackPercentage,
      },
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error ending session',
      error: error.message,
    });
  }
});

// Student: Add note during session
router.post('/add-note/:sessionId', verifyToken, async (req, res) => {
  try {
    const { sessionId } = req.params;
    const { noteText, timestamp } = req.body;

    if (!noteText || timestamp === undefined) {
      return res.status(400).json({
        success: false,
        message: 'Please provide noteText and timestamp',
      });
    }

    const session = await Session.findById(sessionId);
    if (!session) {
      return res.status(404).json({
        success: false,
        message: 'Session not found',
      });
    }

    if (session.userId.toString() !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Not authorized to add notes to this session',
      });
    }

    session.notes.push({
      noteText,
      timestamp,
      createdAt: new Date(),
    });

    await session.save();

    res.status(200).json({
      success: true,
      message: 'Note added successfully',
      notes: session.notes,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error adding note',
      error: error.message,
    });
  }
});

// Student: Add bookmark during session
router.post('/add-bookmark/:sessionId', verifyToken, async (req, res) => {
  try {
    const { sessionId } = req.params;
    const { timestamp, title } = req.body;

    if (timestamp === undefined || !title) {
      return res.status(400).json({
        success: false,
        message: 'Please provide timestamp and title',
      });
    }

    const session = await Session.findById(sessionId);
    if (!session) {
      return res.status(404).json({
        success: false,
        message: 'Session not found',
      });
    }

    if (session.userId.toString() !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Not authorized to add bookmarks to this session',
      });
    }

    session.bookmarks.push({
      timestamp,
      title,
      createdAt: new Date(),
    });

    await session.save();

    res.status(200).json({
      success: true,
      message: 'Bookmark added successfully',
      bookmarks: session.bookmarks,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error adding bookmark',
      error: error.message,
    });
  }
});

// Student: Get their session history
router.get('/my-sessions', verifyToken, async (req, res) => {
  try {
    const { department, courseId, status } = req.query;

    // Build filter
    const filter = { userId: req.user.id };
    if (department) filter.department = department;
    if (courseId) filter.courseId = courseId;
    if (status) filter.completionStatus = status;

    // Get sessions
    const sessions = await Session.find(filter)
      .populate('courseId', 'title department')
      .sort({ sessionStartTime: -1 });

    res.status(200).json({
      success: true,
      totalSessions: sessions.length,
      sessions,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error retrieving sessions',
      error: error.message,
    });
  }
});

// Student: Get single session details
router.get('/session/:sessionId', verifyToken, async (req, res) => {
  try {
    const { sessionId } = req.params;

    const session = await Session.findById(sessionId)
      .populate('courseId')
      .populate('userId', 'name email');

    if (!session) {
      return res.status(404).json({
        success: false,
        message: 'Session not found',
      });
    }

    // Verify ownership
    if (session.userId._id.toString() !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Not authorized to view this session',
      });
    }

    res.status(200).json({
      success: true,
      session,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error retrieving session',
      error: error.message,
    });
  }
});

// Get IT department sessions analytics (for instructors/admins)
router.get('/analytics/it-department', verifyToken, async (req, res) => {
  try {
    // Get all IT department sessions
    const sessions = await Session.find({ department: 'IT' })
      .populate('courseId', 'title')
      .populate('userId', 'name email');

    // Calculate analytics
    const totalSessions = sessions.length;
    const completedSessions = sessions.filter(s => s.completionStatus === 'Completed').length;
    const abandonedSessions = sessions.filter(s => s.completionStatus === 'Abandoned').length;
    const avgEngagementScore = sessions.length > 0 
      ? (sessions.reduce((sum, s) => sum + s.engagementScore, 0) / sessions.length).toFixed(2)
      : 0;
    const avgSessionDuration = sessions.length > 0
      ? Math.round(sessions.reduce((sum, s) => sum + s.sessionDuration, 0) / sessions.length)
      : 0;
    const avgPlaybackPercentage = sessions.length > 0
      ? (sessions.reduce((sum, s) => sum + s.playbackPercentage, 0) / sessions.length).toFixed(2)
      : 0;

    // Group by course
    const byCourseSessions = {};
    sessions.forEach(session => {
      const courseTitle = session.courseId.title;
      if (!byCourseSessions[courseTitle]) {
        byCourseSessions[courseTitle] = {
          count: 0,
          completed: 0,
          avgEngagement: 0,
          totalEngagement: 0,
        };
      }
      byCourseSessions[courseTitle].count++;
      byCourseSessions[courseTitle].totalEngagement += session.engagementScore;
      if (session.completionStatus === 'Completed') {
        byCourseSessions[courseTitle].completed++;
      }
    });

    // Calculate average engagement per course
    Object.keys(byCourseSessions).forEach(course => {
      byCourseSessions[course].avgEngagement = (
        byCourseSessions[course].totalEngagement / byCourseSessions[course].count
      ).toFixed(2);
      delete byCourseSessions[course].totalEngagement;
    });

    res.status(200).json({
      success: true,
      analytics: {
        totalSessions,
        completedSessions,
        completionRate: ((completedSessions / totalSessions) * 100).toFixed(2) + '%',
        abandonedSessions,
        avgEngagementScore,
        avgSessionDuration: `${avgSessionDuration} seconds`,
        avgPlaybackPercentage: `${avgPlaybackPercentage}%`,
        byCourseSessions,
        recentSessions: sessions.slice(0, 10),
      },
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error retrieving analytics',
      error: error.message,
    });
  }
});

module.exports = router;
