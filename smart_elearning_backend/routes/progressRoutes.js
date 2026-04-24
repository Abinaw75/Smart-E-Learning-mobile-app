const express = require('express');
const { db } = require('../config/firebase');
const { verifyToken, checkRole } = require('../middleware/auth');

const router = express.Router();

// ============== PROGRESS API ==============

// Student: Get user progress
router.get('/progress/:userId', verifyToken, async (req, res) => {
  try {
    const { userId } = req.params;

    // Verify user can only access their own progress
    if (req.user.id !== userId && req.user.role !== 'Admin') {
      return res.status(403).json({
        success: false,
        message: 'Unauthorized to access this user progress',
      });
    }

    // Get all course progress for the user
    const userProgress = await UserQuizProgress.find({
      userId: userId,
    }).populate('courseId', 'title description youtubeUrl instructor');

    if (!userProgress || userProgress.length === 0) {
      return res.status(200).json({
        success: true,
        data: {
          userId: userId,
          lastWatchedCourse: null,
          courses: [],
          totalProgressPercentage: 0,
        },
      });
    }

    // Find the most recently watched course
    const lastWatchedCourse = userProgress.reduce((prev, current) =>
      new Date(prev.updatedAt) > new Date(current.updatedAt) ? prev : current
    );

    // Format courses data
    const coursesData = userProgress.map((progress) => ({
      id: progress.courseId._id,
      title: progress.courseId.title,
      description: progress.courseId.description,
      youtubeUrl: progress.courseId.youtubeUrl,
      instructor: progress.courseId.instructor,
      watchedTimestamp: progress.watchDuration || 0,
      totalDuration: progress.totalDuration || 0,
      isCompleted: progress.videoWatched,
      progressPercentage: progress.totalDuration
        ? Math.round((progress.watchDuration / progress.totalDuration) * 100)
        : 0,
    }));

    // Calculate total progress percentage
    const completedCourses = coursesData.filter((c) => c.isCompleted).length;
    const totalProgressPercentage = Math.round(
      (completedCourses / coursesData.length) * 100
    );

    res.status(200).json({
      success: true,
      data: {
        userId: userId,
        lastWatchedCourse: {
          id: lastWatchedCourse.courseId._id,
          title: lastWatchedCourse.courseId.title,
          watchedTimestamp: lastWatchedCourse.watchDuration || 0,
          totalDuration: lastWatchedCourse.totalDuration || 0,
          progressPercentage: lastWatchedCourse.totalDuration
            ? Math.round(
                (lastWatchedCourse.watchDuration /
                  lastWatchedCourse.totalDuration) *
                  100
              )
            : 0,
        },
        courses: coursesData,
        totalProgressPercentage: totalProgressPercentage,
      },
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching user progress',
      error: error.message,
    });
  }
});

// Student: Save progress for a course
router.post('/progress/save', verifyToken, async (req, res) => {
  try {
    const { userId, courseId, watchedTimestamp, isCompleted } = req.body;

    // Validation
    if (!userId || !courseId || watchedTimestamp === null) {
      return res.status(400).json({
        success: false,
        message:
          'Please provide userId, courseId, and watchedTimestamp',
      });
    }

    // Verify user can only save their own progress
    if (req.user.id !== userId && req.user.role !== 'Admin') {
      return res.status(403).json({
        success: false,
        message: 'Unauthorized to save progress for this user',
      });
    }

    // Find or create progress record
    let progress = await UserQuizProgress.findOne({
      userId: userId,
      courseId: courseId,
    });

    if (!progress) {
      progress = new UserQuizProgress({
        userId: userId,
        courseId: courseId,
        watchDuration: watchedTimestamp,
        videoWatched: isCompleted || false,
      });
    } else {
      progress.watchDuration = watchedTimestamp;
      if (isCompleted) {
        progress.videoWatched = true;
      }
    }

    await progress.save();

    res.status(200).json({
      success: true,
      message: 'Progress saved successfully',
      data: {
        userId: userId,
        courseId: courseId,
        watchedTimestamp: progress.watchDuration,
        isCompleted: progress.videoWatched,
      },
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error saving progress',
      error: error.message,
    });
  }
});

// ============== COMPLETED VIDEOS API ==============

// Student: Get completed videos
router.get('/completed/:userId', verifyToken, async (req, res) => {
  try {
    const { userId } = req.params;

    // Verify user can only access their own data
    if (req.user.id !== userId && req.user.role !== 'Admin') {
      return res.status(403).json({
        success: false,
        message: 'Unauthorized to access this user data',
      });
    }

    // Get completed courses
    const completedCourses = await UserQuizProgress.find({
      userId: userId,
      videoWatched: true,
    })
      .populate('courseId', 'title description instructor department')
      .sort({ updatedAt: -1 });

    const completedVideos = completedCourses.map((item) => ({
      id: item.courseId._id,
      courseId: item.courseId._id,
      title: item.courseId.title,
      description: item.courseId.description,
      instructor: item.courseId.instructor,
      department: item.courseId.department,
      completedDate: item.updatedAt,
      score: item.quizScore || '--',
    }));

    res.status(200).json({
      success: true,
      count: completedVideos.length,
      completedVideos: completedVideos,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching completed videos',
      error: error.message,
    });
  }
});

// Student: Mark video as completed
router.post('/completed/mark', verifyToken, async (req, res) => {
  try {
    const { userId, courseId } = req.body;

    // Validation
    if (!userId || !courseId) {
      return res.status(400).json({
        success: false,
        message: 'Please provide userId and courseId',
      });
    }

    // Verify user can only mark their own videos
    if (req.user.id !== userId && req.user.role !== 'Admin') {
      return res.status(403).json({
        success: false,
        message: 'Unauthorized to mark completion for this user',
      });
    }

    // Find progress record
    let progress = await UserQuizProgress.findOne({
      userId: userId,
      courseId: courseId,
    });

    if (!progress) {
      // Create new progress record if doesn't exist
      progress = new UserQuizProgress({
        userId: userId,
        courseId: courseId,
        videoWatched: true,
        watchDuration: 100,
      });
    } else {
      progress.videoWatched = true;
    }

    await progress.save();

    res.status(200).json({
      success: true,
      message: 'Video marked as completed',
      data: {
        userId: userId,
        courseId: courseId,
        completed: true,
      },
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error marking video as completed',
      error: error.message,
    });
  }
});

// ============== RESOURCES API ==============

// All: Get resources
router.get('/resources', async (req, res) => {
  try {
    // Fetch resources from database
    // TODO: Implement actual resource fetching from database
    const resources = [];

    res.status(200).json({
      success: true,
      count: resources.length,
      resources: resources,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching resources',
      error: error.message,
    });
  }
});

module.exports = router;
