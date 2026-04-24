#!/usr/bin/env node

const path = require('path');
const admin = require('firebase-admin');

const serviceAccount = require(path.resolve(
  __dirname,
  '..',
  '..',
  'serviceAccountKey.json',
));

if (!admin.apps.length) {
  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount),
    storageBucket: `${serviceAccount.project_id}.appspot.com`,
  });
}

const db = admin.firestore();

async function createStudyMaterialCollection() {
  const collectionRef = db.collection('study_material_files');
  const metadataRef = collectionRef.doc('_collection_metadata');

  await metadataRef.set(
    {
      initialized: true,
      description: 'Stores uploaded study material file metadata',
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      version: 1,
    },
    { merge: true },
  );

  console.log('Created or updated Firestore collection: study_material_files');
  console.log('Seed document: study_material_files/_collection_metadata');
}

createStudyMaterialCollection()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error('Failed to create study_material_files collection:', error);
    process.exit(1);
  });