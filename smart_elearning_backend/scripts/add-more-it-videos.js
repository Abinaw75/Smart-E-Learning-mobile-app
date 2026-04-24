#!/usr/bin/env node

/**
 * Add Additional IT Videos Script - Firebase/Firestore Version
 * This script adds 3 more IT videos to the system using Firestore
 * Run: node scripts/add-more-it-videos.js
 */

const admin = require('firebase-admin');
const dotenv = require('dotenv');
const path = require('path');

dotenv.config();

// Initialize Firebase Admin SDK
const firebaseConfig = {
  type: process.env.FIREBASE_TYPE,
  project_id: process.env.FIREBASE_PROJECT_ID,
  private_key_id: process.env.FIREBASE_PRIVATE_KEY_ID,
  private_key: process.env.FIREBASE_PRIVATE_KEY?.replace(/\\n/g, '\n'),
  client_email: process.env.FIREBASE_CLIENT_EMAIL,
  client_id: process.env.FIREBASE_CLIENT_ID,
  auth_uri: process.env.FIREBASE_AUTH_URI,
  token_uri: process.env.FIREBASE_TOKEN_URI,
  auth_provider_x509_cert_url: process.env.FIREBASE_AUTH_PROVIDER_X509_CERT_URL,
  client_x509_cert_url: process.env.FIREBASE_CLIENT_X509_CERT_URL,
};

if (!admin.apps.length) {
  admin.initializeApp({
    credential: admin.credential.cert(firebaseConfig),
  });
}

const db = admin.firestore();

// Additional IT videos
const itVideos = [
  {
    title: 'IT Advanced Networking',
    description: 'Advanced networking concepts and architecture for enterprise systems',
    youtubeUrl: 'https://youtu.be/elMLxWBzLeQ',
    instructor: 'IT Department',
    department: 'IT',
  },
  {
    title: 'IT Database Management',
    description: 'Database design, management, and optimization techniques',
    youtubeUrl: 'https://youtu.be/8KrtcqB9nOg',
    instructor: 'IT Department',
    department: 'IT',
  },
  {
    title: 'IT DevOps and Deployment',
    description: 'DevOps practices, CI/CD pipelines, and cloud deployment strategies',
    youtubeUrl: 'https://youtu.be/pB8pPZsED8Y',
    instructor: 'IT Department',
    department: 'IT',
  },
];

async function addVideos() {
  try {
    console.log('🔗 Connecting to Firestore...');
    console.log('✓ Connected to Firestore\n');

    console.log(`📚 Adding ${itVideos.length} additional IT videos...\n`);

    let addedCount = 0;
    let skippedCount = 0;

    for (const videoData of itVideos) {
      try {
        // Check if video already exists
        const existingQuery = await db
          .collection('courses')
          .where('youtubeUrl', '==', videoData.youtubeUrl)
          .limit(1)
          .get();

        if (!existingQuery.empty) {
          console.log(`⏭️  Skipped: "${videoData.title}" (already exists)`);
          skippedCount++;
          continue;
        }

        // Create new course document
        const courseRef = await db.collection('courses').add({
          ...videoData,
          status: 'Approved',
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });

        console.log(`✓ Added: "${videoData.title}"`);
        console.log(`   URL: ${videoData.youtubeUrl}`);
        console.log(`   Course ID: ${courseRef.id}\n`);
        addedCount++;
      } catch (error) {
        console.error(`❌ Error adding "${videoData.title}":`, error.message);
      }
    }

    console.log('📊 Summary:');
    console.log(`   ✓ Added: ${addedCount} videos`);
    console.log(`   ⏭️  Skipped: ${skippedCount} videos (already exist)\n`);
    console.log('✅ Setup completed successfully!');
    process.exit(0);
  } catch (error) {
    console.error('❌ Error:', error.message);
    process.exit(1);
  }
}

addVideos();
