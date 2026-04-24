#!/usr/bin/env node

/**
 * ⚠️  DEPRECATED: IT Department Learning Sessions Setup Script
 * This script creates dummy/sample learning sessions for testing purposes.
 * It has been deprecated as part of cleanup efforts to remove dummy data.
 * Do NOT use in production environments.
 * 
 * For production data, use the actual user interface to create sessions.
 */

const mongoose = require('mongoose');
const dotenv = require('dotenv');
const Session = require('../models/Session');
const Course = require('../models/Course');
const User = require('../models/User');

dotenv.config();

async function setupSessions() {
  try {
    console.log('🔗 Connecting to MongoDB...');
    await mongoose.connect(process.env.MONGODB_URL);
    console.log('✓ Connected to MongoDB\n');

    // Get IT courses
    const itCourses = await Course.find({ department: 'IT', status: 'Approved' });
    if (itCourses.length === 0) {
      console.log('⚠️  No IT courses found. Please add IT courses first.');
      process.exit(0);
    }

    console.log(`📚 Found ${itCourses.length} IT courses\n`);

    // Get or create test students
    let student1 = await User.findOne({ email: 'student1@elearning.com' });
    if (!student1) {
      student1 = new User({
        name: 'Student One',
        email: 'student1@elearning.com',
        password: 'StudentPass123',
        role: 'Student',
      });
      await student1.save();
      console.log('✓ Created student1');
    }

    let student2 = await User.findOne({ email: 'student2@elearning.com' });
    if (!student2) {
      student2 = new User({
        name: 'Student Two',
        email: 'student2@elearning.com',
        password: 'StudentPass123',
        role: 'Student',
      });
      await student2.save();
      console.log('✓ Created student2');
    }

    console.log('\n🎓 Creating individual learning sessions for IT courses...\n');

    let sessionCount = 0;

    // Create sessions for each course
    for (const course of itCourses) {
      // Create 2 sessions per course (one from each student)
      for (const student of [student1, student2]) {
        try {
          // Check if session already exists
          const existingSession = await Session.findOne({
            userId: student._id,
            courseId: course._id,
          });

          if (existingSession) {
            console.log(
              `⏭️  Skipped: Session for "${student.name}" in "${course.title}" (already exists)`
            );
            continue;
          }

          // Create new session with realistic data
          const sessionStartTime = new Date();
          sessionStartTime.setDate(
            sessionStartTime.getDate() - Math.floor(Math.random() * 7)
          ); // Random past date
          const sessionEndTime = new Date(sessionStartTime);
          sessionEndTime.setMinutes(
            sessionEndTime.getMinutes() + Math.floor(Math.random() * 120) + 10
          ); // 10-130 minutes

          const durationSeconds = Math.round(
            (sessionEndTime - sessionStartTime) / 1000
          );
          const playbackPercentage = Math.floor(Math.random() * 101); // 0-100%

          const session = new Session({
            userId: student._id,
            courseId: course._id,
            department: 'IT',
            sessionStartTime,
            sessionEndTime,
            sessionDuration: durationSeconds,
            contentViewed: true,
            videoPlaybackTime: Math.floor((playbackPercentage / 100) * 3600), // Assume 1 hour video
            videoTotalTime: 3600,
            playbackPercentage,
            completionStatus:
              playbackPercentage >= 80
                ? 'Completed'
                : playbackPercentage > 0
                ? 'InProgress'
                : 'Abandoned',
            isActive: false,
            engagementScore: Math.round(
              playbackPercentage * 0.7 + Math.random() * 30
            ),
            interactions: [
              {
                action: 'play',
                timestamp: sessionStartTime,
                details: { autoplay: true },
              },
              {
                action: 'pause',
                timestamp: new Date(
                  sessionStartTime.getTime() + durationSeconds * 500
                ),
                details: { duration: durationSeconds * 0.5 },
              },
            ],
            notes: [
              {
                noteText: `Important concept: ${course.title}.`,
                timestamp: Math.floor((playbackPercentage / 100) * 3600),
              },
            ],
            bookmarks: [
              {
                timestamp: Math.floor((playbackPercentage / 100) * 3600 * 0.5),
                title: 'Key Topic',
              },
            ],
          });

          await session.save();
          console.log(`✓ Created session: "${student.name}" → "${course.title}"`);
          console.log(`   Duration: ${durationSeconds} seconds`);
          console.log(`   Video watched: ${playbackPercentage}%`);
          console.log(`   Completion: ${session.completionStatus}\n`);
          sessionCount++;
        } catch (error) {
          console.error(
            `❌ Error creating session for "${student.name}" in "${course.title}":`,
            error.message
          );
        }
      }
    }

    console.log('📊 Summary:');
    console.log(`   ✓ Created: ${sessionCount} individual learning sessions`);
    console.log(`   📚 IT Courses: ${itCourses.length}`);
    console.log(`   👥 Test Students: 2 (student1@elearning.com, student2@elearning.com)\n`);
    
    console.log('📝 Available Session Endpoints:');
    console.log('   POST   /api/sessions/start-session');
    console.log('   PUT    /api/sessions/update-session/:sessionId');
    console.log('   PUT    /api/sessions/end-session/:sessionId');
    console.log('   POST   /api/sessions/add-note/:sessionId');
    console.log('   POST   /api/sessions/add-bookmark/:sessionId');
    console.log('   GET    /api/sessions/my-sessions');
    console.log('   GET    /api/sessions/session/:sessionId');
    console.log('   GET    /api/sessions/analytics/it-department\n');
    
    console.log('✅ IT Department session setup completed successfully!');

    process.exit(0);
  } catch (error) {
    console.error('❌ Error:', error.message);
    process.exit(1);
  }
}

setupSessions();
