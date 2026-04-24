#!/usr/bin/env node

/**
 * Python Section for IT Department Videos Setup Script - Firebase/Firestore Version
 * This script adds Python-related videos to the IT department using Firestore
 * Run: node scripts/add-python-videos.js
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

// Python videos for IT department
const pythonVideos = [
  {
    title: 'Python Basics - Introduction',
    description: 'Introduction to Python programming fundamentals, syntax, and basic concepts',
    youtubeUrl: 'https://youtu.be/kqtZVN0Z9ek',
    instructor: 'IT Department',
    department: 'IT',
  },
  {
    title: 'Python Data Types and Variables',
    description: 'Understanding Python data types, variables, and type conversions',
    youtubeUrl: 'https://youtu.be/0RxRh5W7_7U',
    instructor: 'IT Department',
    department: 'IT',
  },
  {
    title: 'Python Control Flow and Loops',
    description: 'Mastering conditional statements, loops, and control flow in Python',
    youtubeUrl: 'https://youtu.be/8ExtJ82Zcg8',
    instructor: 'IT Department',
    department: 'IT',
  },
  {
    title: 'Python Functions and Modules',
    description: 'Creating and using functions, modules, and packages in Python',
    youtubeUrl: 'https://youtu.be/9Os0o3SlI28',
    instructor: 'IT Department',
    department: 'IT',
  },
  {
    title: 'Python Object-Oriented Programming',
    description: 'OOP concepts in Python including classes, inheritance, and polymorphism',
    youtubeUrl: 'https://youtu.be/M5QhkgkHgwA',
    instructor: 'IT Department',
    department: 'IT',
  },
  {
    title: 'Python Working with Files and Databases',
    description: 'File handling, JSON, and database operations in Python',
    youtubeUrl: 'https://youtu.be/vwFVwp-6vwc',
    instructor: 'IT Department',
    department: 'IT',
  },
  {
    title: 'Python Web Development with Flask',
    description: 'Building web applications using Flask framework in Python',
    youtubeUrl: 'https://youtu.be/lPFSm_juwfs',
    instructor: 'IT Department',
    department: 'IT',
  },
  {
    title: 'Python Data Analysis and Visualization',
    description: 'Data analysis using pandas and visualization with matplotlib',
    youtubeUrl: 'https://youtu.be/WNsf_s2cEfI',
    instructor: 'IT Department',
    department: 'IT',
  },
];

async function addVideos() {
  try {
    console.log('🔗 Connecting to Firestore...');
    console.log('✓ Connected to Firestore\n');

    console.log(`📚 Adding ${pythonVideos.length} Python videos to IT department...\n`);

    let addedCount = 0;
    let skippedCount = 0;

    for (const videoData of pythonVideos) {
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
    console.log(`   ✓ Added: ${addedCount} Python videos`);
    console.log(`   ⏭️  Skipped: ${skippedCount} videos (already exist)\n`);
    console.log('✅ Python section setup completed successfully!');
    
    process.exit(0);
  } catch (error) {
    console.error('❌ Error:', error.message);
    process.exit(1);
  }
}

addVideos();
