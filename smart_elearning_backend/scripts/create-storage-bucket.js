#!/usr/bin/env node

const path = require('path');
const { Storage } = require('@google-cloud/storage');

const serviceAccount = require(path.resolve(
  __dirname,
  '..',
  '..',
  'serviceAccountKey.json',
));

const projectId = serviceAccount.project_id;
const bucketName = `${projectId}.firebasestorage.app`;
const storage = new Storage({
  projectId,
  credentials: serviceAccount,
});

async function ensureBucket() {
  const bucket = storage.bucket(bucketName);
  const [exists] = await bucket.exists();

  if (exists) {
    console.log(`Bucket already exists: ${bucketName}`);
    return;
  }

  await storage.createBucket(bucketName, {
    location: 'ASIA-SOUTH1',
    uniformBucketLevelAccess: true,
  });

  console.log(`Created storage bucket: ${bucketName}`);
}

ensureBucket()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error('Failed to create storage bucket:', error.message);
    process.exit(1);
  });