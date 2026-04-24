/**
 * Verify Video URLs in Firestore
 * This script checks all lessons in Firestore and validates that video URLs are correct
 * 
 * Usage: node verify_urls.js
 */

const admin = require('firebase-admin');
const path = require('path');

// Initialize Firebase Admin
const serviceAccountPath = path.join(__dirname, '../serviceAccountKey.json');
const serviceAccount = require(serviceAccountPath);

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  projectId: serviceAccount.project_id,
});

const db = admin.firestore();

/**
 * Valid YouTube URL patterns
 */
const VALID_PATTERNS = {
  youtube_standard: /^https?:\/\/(www\.)?youtube\.com\/watch\?v=([a-zA-Z0-9_-]{11})/,
  youtu_be: /^https?:\/\/youtu\.be\/([a-zA-Z0-9_-]{11})/,
};

/**
 * Extract video ID from URL
 */
function extractVideoId(url) {
  for (const [format, regex] of Object.entries(VALID_PATTERNS)) {
    const match = url.match(regex);
    if (match) {
      return {
        videoId: match[2] || match[1],
        format: format,
        valid: true,
      };
    }
  }
  return { videoId: null, format: null, valid: false };
}

/**
 * Main verification function
 */
async function verifyUrls() {
  console.log('🔍 Verifying all video URLs in Firestore...\n');

  try {
    // Get all lessons
    const lessonsSnapshot = await db.collection('lessons').get();

    if (lessonsSnapshot.empty) {
      console.log('⚠️  No lessons found in Firestore!');
      console.log('   To add test data, run: node scripts/setup_test_data.js\n');
      console.log('📚 If you want to add test data with valid URLs:');
      console.log('   - Run: node scripts/setup_test_data.js');
      console.log('   - Then reload the app at http://localhost:5000\n');
      process.exit(0);
      return;
    }

    let validCount = 0;
    let invalidCount = 0;
    const issues = [];

    // Check each lesson
    console.log(`Found ${lessonsSnapshot.size} lessons to verify:\n`);
    console.log('┌─────────────────────────────────────────────────┐');

    for (const doc of lessonsSnapshot.docs) {
      const lesson = doc.data();
      const videoUrl = lesson.videoUrl || '';

      console.log(`│ Lesson: ${lesson.title}`);
      console.log(`│ URL: ${videoUrl.substring(0, 50)}${videoUrl.length > 50 ? '...' : ''}`);

      if (!videoUrl || videoUrl.trim() === '') {
        console.log('│ Status: ❌ EMPTY (No URL provided)\n');
        invalidCount++;
        issues.push({
          id: doc.id,
          title: lesson.title,
          issue: 'No URL provided',
        });
        continue;
      }

      const extraction = extractVideoId(videoUrl);

      if (extraction.valid) {
        console.log(`│ Format: ${extraction.format}`);
        console.log(`│ Video ID: ${extraction.videoId}`);
        console.log(`│ Status: ✅ VALID\n`);
        validCount++;
      } else {
        console.log(`│ Status: ❌ INVALID URL FORMAT`);
        console.log(`│ Expected: https://www.youtube.com/watch?v=VIDEO_ID`);
        console.log(`│           or https://youtu.be/VIDEO_ID\n`);
        invalidCount++;
        issues.push({
          id: doc.id,
          title: lesson.title,
          issue: `Invalid format: ${videoUrl}`,
        });
      }
    }

    console.log('└─────────────────────────────────────────────────┘\n');

    // Summary
    console.log(`📊 Summary:`);
    console.log(`   ✅ Valid URLs: ${validCount}`);
    console.log(`   ❌ Invalid URLs: ${invalidCount}`);
    console.log(`   📈 Success Rate: ${((validCount / (validCount + invalidCount)) * 100).toFixed(1)}%\n`);

    // Issues
    if (issues.length > 0) {
      console.log('⚠️  Issues Found:');
      issues.forEach((issue, index) => {
        console.log(`   ${index + 1}. "${issue.title}" (ID: ${issue.id})`);
        console.log(`      → ${issue.issue}\n`);
      });

      console.log('📝 To fix issues:');
      console.log('   1. Go to firestore.google.com');
      console.log('   2. Open the "lessons" collection');
      console.log('   3. Edit the document');
      console.log('   4. Update "videoUrl" field with valid YouTube URL\n');
    }

    if (validCount === lessonsSnapshot.size && validCount > 0) {
      console.log('✅ All URLs are valid! You can safely test the app.\n');
      console.log('📱 Next steps:');
      console.log('   1. Open app at http://localhost:5000');
      console.log('   2. Select a department and course');
      console.log('   3. Click a lesson to play the video\n');
    }

    process.exit(0);
  } catch (error) {
    console.error('❌ Error verifying URLs:', error.message);
    process.exit(1);
  }
}

// Run verification
verifyUrls();
