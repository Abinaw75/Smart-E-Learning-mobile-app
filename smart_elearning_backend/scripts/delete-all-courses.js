const admin = require('firebase-admin');
const path = require('path');

const serviceAccount = require(path.resolve(
  __dirname,
  '..',
  '..',
  'serviceAccountKey.json',
));

// Initialize Firebase Admin
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

async function deleteAllCourses() {
  try {
    console.log('🗑️  Starting to delete all courses...');

    const snapshot = await db.collection('courses').get();

    if (snapshot.empty) {
      console.log('✓ No courses found to delete');
      process.exit(0);
    }

    console.log(`Found ${snapshot.size} courses. Deleting...`);

    let deletedCount = 0;

    for (const doc of snapshot.docs) {
      await db.collection('courses').doc(doc.id).delete();
      deletedCount++;
      console.log(`  ✓ Deleted: ${doc.id} (${deletedCount}/${snapshot.size})`);
    }

    console.log(`\n✅ Successfully deleted all ${deletedCount} courses!`);
    process.exit(0);
  } catch (error) {
    console.error('❌ Error deleting courses:', error.message);
    process.exit(1);
  }
}

deleteAllCourses();
