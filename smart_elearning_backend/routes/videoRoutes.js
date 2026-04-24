const express = require('express');
const { verifyToken, checkRole } = require('../middleware/auth');

const router = express.Router();

// Simple in-memory storage for videos (in production, use a database)
// Structure: { id, title, videoUrl, durationMinutes, description, platform, uploadedBy, uploadedAt }
let uploadedVideos = [];
let videoIdCounter = 1;

// POST: Staff uploads a video by URL
router.post(
  '/upload-url',
  verifyToken,
  checkRole(['Staff', 'Admin']),
  async (req, res) => {
    try {
      const { title, videoUrl, durationMinutes, description, platform } =
        req.body;

      // Validation
      if (!title || !videoUrl || !durationMinutes) {
        return res.status(400).json({
          success: false,
          message: 'Please provide title, videoUrl, and durationMinutes',
        });
      }

      if (durationMinutes <= 0) {
        return res.status(400).json({
          success: false,
          message: 'Duration must be greater than 0',
        });
      }

      // Validate URL format
      try {
        new URL(videoUrl);
      } catch (e) {
        return res.status(400).json({
          success: false,
          message: 'Invalid URL format',
        });
      }

      // Create video record
      const video = {
        id: videoIdCounter++,
        title,
        videoUrl,
        durationMinutes,
        description: description || '',
        platform: platform || 'Unknown',
        uploadedBy: req.user.id,
        uploadedAt: new Date(),
        status: 'Active', // Can be Active, Inactive, or Pending
      };

      uploadedVideos.push(video);

      res.status(201).json({
        success: true,
        message: 'Video uploaded successfully',
        video: {
          id: video.id,
          title: video.title,
          platform: video.platform,
          durationMinutes: video.durationMinutes,
          uploadedAt: video.uploadedAt,
        },
      });
    } catch (error) {
      res.status(500).json({
        success: false,
        message: 'Error uploading video',
        error: error.message,
      });
    }
  }
);

// GET: List all uploaded videos
router.get(
  '/list',
  verifyToken,
  checkRole(['Staff', 'Admin']),
  async (req, res) => {
    try {
      const { platform, status } = req.query;

      let videos = uploadedVideos;

      // Filter by platform if provided
      if (platform) {
        videos = videos.filter(v => v.platform === platform);
      }

      // Filter by status if provided
      if (status) {
        videos = videos.filter(v => v.status === status);
      }

      res.status(200).json({
        success: true,
        count: videos.length,
        videos: videos.map(v => ({
          id: v.id,
          title: v.title,
          platform: v.platform,
          durationMinutes: v.durationMinutes,
          uploadedAt: v.uploadedAt,
          status: v.status,
        })),
      });
    } catch (error) {
      res.status(500).json({
        success: false,
        message: 'Error fetching videos',
        error: error.message,
      });
    }
  }
);

// GET: Get specific video details
router.get(
  '/:videoId',
  verifyToken,
  checkRole(['Staff', 'Admin', 'Student']),
  async (req, res) => {
    try {
      const video = uploadedVideos.find(v => v.id === parseInt(req.params.videoId));

      if (!video) {
        return res.status(404).json({
          success: false,
          message: 'Video not found',
        });
      }

      res.status(200).json({
        success: true,
        video: {
          id: video.id,
          title: video.title,
          videoUrl: video.videoUrl,
          durationMinutes: video.durationMinutes,
          description: video.description,
          platform: video.platform,
          uploadedAt: video.uploadedAt,
          status: video.status,
        },
      });
    } catch (error) {
      res.status(500).json({
        success: false,
        message: 'Error fetching video',
        error: error.message,
      });
    }
  }
);

// PATCH: Update video details
router.patch(
  '/:videoId',
  verifyToken,
  checkRole(['Staff', 'Admin']),
  async (req, res) => {
    try {
      const video = uploadedVideos.find(v => v.id === parseInt(req.params.videoId));

      if (!video) {
        return res.status(404).json({
          success: false,
          message: 'Video not found',
        });
      }

      // Check if user is the uploader or admin
      if (video.uploadedBy !== req.user.id && req.user.role !== 'Admin') {
        return res.status(403).json({
          success: false,
          message: 'Unauthorized: You can only edit your own videos',
        });
      }

      // Update allowed fields
      const { title, description, durationMinutes, status } = req.body;

      if (title) video.title = title;
      if (description !== undefined) video.description = description;
      if (durationMinutes) video.durationMinutes = durationMinutes;
      if (status && ['Active', 'Inactive', 'Pending'].includes(status)) {
        video.status = status;
      }

      res.status(200).json({
        success: true,
        message: 'Video updated successfully',
        video: {
          id: video.id,
          title: video.title,
          durationMinutes: video.durationMinutes,
          status: video.status,
        },
      });
    } catch (error) {
      res.status(500).json({
        success: false,
        message: 'Error updating video',
        error: error.message,
      });
    }
  }
);

// DELETE: Delete video
router.delete(
  '/:videoId',
  verifyToken,
  checkRole(['Staff', 'Admin']),
  async (req, res) => {
    try {
      const videoIndex = uploadedVideos.findIndex(
        v => v.id === parseInt(req.params.videoId)
      );

      if (videoIndex === -1) {
        return res.status(404).json({
          success: false,
          message: 'Video not found',
        });
      }

      const video = uploadedVideos[videoIndex];

      // Check if user is the uploader or admin
      if (video.uploadedBy !== req.user.id && req.user.role !== 'Admin') {
        return res.status(403).json({
          success: false,
          message: 'Unauthorized: You can only delete your own videos',
        });
      }

      uploadedVideos.splice(videoIndex, 1);

      res.status(200).json({
        success: true,
        message: 'Video deleted successfully',
      });
    } catch (error) {
      res.status(500).json({
        success: false,
        message: 'Error deleting video',
        error: error.message,
      });
    }
  }
);

// GET: Get videos by platform
router.get(
  '/filter/platform/:platform',
  verifyToken,
  async (req, res) => {
    try {
      const platform = req.params.platform;
      const videos = uploadedVideos.filter(v => v.platform === platform && v.status === 'Active');

      res.status(200).json({
        success: true,
        count: videos.length,
        videos: videos.map(v => ({
          id: v.id,
          title: v.title,
          platform: v.platform,
          durationMinutes: v.durationMinutes,
          uploadedAt: v.uploadedAt,
        })),
      });
    } catch (error) {
      res.status(500).json({
        success: false,
        message: 'Error fetching videos',
        error: error.message,
      });
    }
  }
);

module.exports = router;
