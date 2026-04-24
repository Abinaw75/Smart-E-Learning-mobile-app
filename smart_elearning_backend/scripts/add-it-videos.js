#!/usr/bin/env node

/**
 * IT Department Videos Setup Script - Firebase/Firestore Version
 * This script adds 6 IT videos to the system using Firestore
 * Run: node scripts/add-it-videos.js
 */

const admin = require('firebase-admin');
const dotenv = require('dotenv');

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

// Videos to add
const itVideos = [
  {
    title: 'IT Fundamentals - Part 1',
    description: 'Introduction to IT basics and core concepts in information technology',
    youtubeUrl: 'https://youtu.be/tbV5VnEr_04',
    instructor: 'IT Department',
    department: 'IT',
  },
  {
    title: 'IT Fundamentals - Part 2',
    description: 'Continuing IT foundations with practical applications',
    youtubeUrl: 'https://youtu.be/LbU5CIWHP5c',
    instructor: 'IT Department',
    department: 'IT',
  },
  {
    title: 'IT Infrastructure & Networks',
    description: 'Understanding IT infrastructure and network fundamentals',
    youtubeUrl: 'https://youtu.be/9bNi6ADzQEI',
    instructor: 'IT Department',
    department: 'IT',
  },
  {
    title: 'IT Security Essentials',
    description: 'Essential security concepts and best practices in IT',
    youtubeUrl: 'https://youtu.be/0AMTRwqaQMs',
    instructor: 'IT Department',
    department: 'IT',
  },
  {
    title: 'IT Systems Administration',
    description: 'Systems administration principles and IT management',
    youtubeUrl: 'https://youtu.be/5JvTmXjO5s0',
    instructor: 'IT Department',
    department: 'IT',
  },
  {
    title: 'IT Advanced Topics',
    description: 'Advanced topics in information technology',
    youtubeUrl: 'https://youtu.be/bzyrTx5ie2A',
    instructor: 'IT Department',
    department: 'IT',
  },
];

async function addVideos() {
  try {
    console.log('🔗 Connecting to Firestore...');
    console.log('✓ Connected to Firestore\n');

    console.log(`📚 Adding ${itVideos.length} IT videos...\n`);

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
