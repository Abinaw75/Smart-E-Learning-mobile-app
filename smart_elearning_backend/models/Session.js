const mongoose = require('mongoose');

// Learning Session Schema - tracks individual learning sessions for courses
const sessionSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    courseId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Course',
      required: true,
    },
    department: {
      type: String,
      enum: ['CSE', 'IT', 'AIDS', 'EEE', 'ECE', 'MECH', 'CIVIL'],
      required: true,
    },
    sessionStartTime: {
      type: Date,
      default: Date.now,
    },
    sessionEndTime: {
      type: Date,
      default: null,
    },
    // Duration in seconds
    sessionDuration: {
      type: Number,
      default: 0,
    },
    // Content interaction tracking
    contentViewed: {
      type: Boolean,
      default: false,
    },
    videoPlaybackTime: {
      type: Number, // in seconds
      default: 0,
    },
    videoTotalTime: {
      type: Number, // in seconds
      default: 0,
    },
    playbackPercentage: {
      type: Number, // 0-100
      default: 0,
    },
    // Session quality metrics
    isActive: {
      type: Boolean,
      default: true,
    },
    completionStatus: {
      type: String,
      enum: ['Started', 'InProgress', 'Completed', 'Abandoned'],
      default: 'Started',
    },
    // User interactions during session
    interactions: [
      {
        action: {
          type: String,
          enum: ['play', 'pause', 'resume', 'seek', 'speedChange', 'note', 'bookmark'],
        },
        timestamp: {
          type: Date,
          default: Date.now,
        },
        details: mongoose.Schema.Types.Mixed,
      },
    ],
    // Notes and bookmarks
    notes: [
      {
        noteText: String,
        timestamp: Number, // video timestamp
        createdAt: {
          type: Date,
          default: Date.now,
        },
      },
    ],
    bookmarks: [
      {
        timestamp: Number, // video timestamp
        title: String,
        createdAt: {
          type: Date,
          default: Date.now,
        },
      },
    ],
    // Performance metrics
    engagementScore: {
      type: Number,
      default: 0,
      min: 0,
      max: 100,
    },
    deviceInfo: {
      browser: String,
      os: String,
      screenSize: String,
    },
    ipAddress: String,
    
    createdAt: {
      type: Date,
      default: Date.now,
    },
  },
  { timestamps: true }
);

// Indexes for efficient queries
sessionSchema.index({ userId: 1, department: 1 });
sessionSchema.index({ courseId: 1 });
sessionSchema.index({ userId: 1, courseId: 1 });
sessionSchema.index({ department: 1, sessionStartTime: -1 });
sessionSchema.index({ isActive: 1 });
sessionSchema.index({ completionStatus: 1 });
sessionSchema.index({ userId: 1, sessionStartTime: -1 });

module.exports = mongoose.model('Session', sessionSchema);
