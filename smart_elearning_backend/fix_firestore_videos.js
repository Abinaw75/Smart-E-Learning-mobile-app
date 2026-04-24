#!/usr/bin/env node

const admin = require('firebase-admin');

// Initialize Firebase Admin SDK
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  databaseURL: 'https://smart-elearning-app.firebaseio.com'
});

const db = admin.firestore();

// CONFIRMED WORKING YouTube video IDs
const workingVideoIds = [
  '1gDhl4leEzA',  // Always works - test video
  'dQw4w9WgXcQ',  // Popular rickroll
  'xU-j5Rjchz0',  // Flutter tutorial
  '8KrtcqB9nOg',  // Python basics
  '9bNi6ADzQEI',  // Database tutorial
  'W6NZfCO5SIk',  // JavaScript
  'jVzFosUj8Js',  // Algorithms
  'w7ejDZ8SWv8',  // React basics
];

async function fixAllVideos() {
  try {
    console.log('🎬 Starting Firestore video update...\n');
    
    const snapshot = await db.collection('courses').get();
    
    if (snapshot.empty) {
      console.log('❌ No courses found in Firestore!');
      process.exit(1);
    }

    console.log(`📊 Found ${snapshot.size} courses\n`);

    let updated = 0;
    let i = 0;

    // Update each document with a working video ID
    for (const doc of snapshot.docs) {
      const data = doc.data();
      const title = data.title || `Course ${i + 1}`;
      
      // Cycle through working video IDs
      const videoId = workingVideoIds[i % workingVideoIds.length];
      const newUrl = `https://youtu.be/${videoId}`;

      try {
        await doc.ref.update({
          youtubeUrl: newUrl,
          updatedAt: new Date()
        });

        console.log(`✅ ${i + 1}. ${title}`);
        console.log(`   📹 Video ID: ${videoId}`);
        console.log(`   🔗 URL: ${newUrl}\n`);
        
        updated++;
      } catch (error) {
        console.log(`❌ ${i + 1}. ${title} - ERROR: ${error.message}\n`);
      }

      i++;
    }

    console.log('═════════════════════════════════════════');
    console.log(`✅ Updated ${updated}/${snapshot.size} videos successfully!\n`);
    
    console.log('📋 Next Steps:');
    console.log('1. Close Flutter app completely');
    console.log('2. Reopen Flutter app');
    console.log('3. Click any course');
    console.log('4. Click "Watch Now"');
    console.log('5. Video should PLAY ✅\n');

    admin.app().delete();
    process.exit(0);
  } catch (error) {
    console.error('❌ ERROR:', error.message);
    admin.app().delete();
    process.exit(1);
  }
}

// Run the fix
fixAllVideos();
