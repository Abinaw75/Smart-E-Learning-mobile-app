const mongoose = require('mongoose');

// Course Schema
const courseSchema = new mongoose.Schema(
  {
    title: {
      type: String,
      required: [true, 'Please provide a course title'],
      trim: true,
    },
    description: {
      type: String,
      required: [true, 'Please provide a course description'],
    },
    youtubeUrl: {
      type: String,
      required: [true, 'Please provide a YouTube URL'],
    },
    instructor: {
      type: String,
      required: [true, 'Please provide instructor name'],
      trim: true,
    },
    department: {
      type: String,
      enum: {
        values: ['CSE', 'IT', 'AIDS', 'EEE', 'ECE', 'MECH', 'CIVIL'],
        message: 'Department must be one of: CSE, IT, AIDS, EEE, ECE, MECH, CIVIL',
      },
      required: [true, 'Please provide a department'],
    },
    rating: {
      type: Number,
      default: 0,
      min: 0,
      max: 5,
    },
    ratingCount: {
      type: Number,
      default: 0,
    },
    status: {
      type: String,
      enum: ['Pending', 'Approved', 'Rejected'],
      default: 'Pending',
    },
    views: {
      type: Number,
      default: 0,
    },
    enrollments: {
      type: Number,
      default: 0,
    },
    createdBy: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    approvedBy: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      default: null,
    },
    createdAt: {
      type: Date,
      default: Date.now,
    },
    approvedAt: {
      type: Date,
      default: null,
    },
  },
  { timestamps: true }
);

// Index for efficient queries
courseSchema.index({ status: 1 });
courseSchema.index({ department: 1 });
courseSchema.index({ createdBy: 1 });
courseSchema.index({ createdAt: -1 });
courseSchema.index({ status: 1, department: 1 });

// Create and export Course model
module.exports = mongoose.model('Course', courseSchema);
