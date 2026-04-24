const express = require('express');
const admin = require('firebase-admin');

const router = express.Router();
const db = admin.firestore();

// ============== STUDY MATERIALS API ==============

// POST: Upload study material metadata
router.post('/study-materials', async (req, res) => {
  try {
    const { title, description, course, fileType, fileName, fileSize, url } = req.body;

    // Validate required fields
    if (!title || !description || !course || !url) {
      return res.status(400).json({
        success: false,
        message: 'Missing required fields: title, description, course, url',
      });
    }

    // Create study material document
    const docRef = await db.collection('studyMaterials').add({
      title,
      description,
      course,
      fileType: fileType || 'FILE',
      fileName: fileName || 'Unknown',
      fileSize: fileSize || 0,
      url,
      uploadedAt: admin.firestore.FieldValue.serverTimestamp(),
      isActive: true,
      downloadCount: 0,
    });

    console.log('✅ Study material created:', docRef.id);

    res.status(201).json({
      success: true,
      message: 'Study material uploaded successfully',
      materialId: docRef.id,
      data: {
        id: docRef.id,
        title,
        description,
        course,
        fileType,
        fileName,
      },
    });
  } catch (error) {
    console.error('❌ Error uploading study material:', error);
    res.status(500).json({
      success: false,
      message: 'Error uploading study material',
      error: error.message,
    });
  }
});

// GET: Get all study materials
router.get('/study-materials', async (req, res) => {
  try {
    const snapshot = await db
      .collection('studyMaterials')
      .where('isActive', '==', true)
      .orderBy('uploadedAt', 'desc')
      .get();

    const materials = [];
    snapshot.forEach((doc) => {
      materials.push({
        id: doc.id,
        ...doc.data(),
      });
    });

    console.log(`✅ Fetched ${materials.length} study materials`);

    res.status(200).json({
      success: true,
      count: materials.length,
      materials,
    });
  } catch (error) {
    console.error('❌ Error fetching study materials:', error);
    res.status(500).json({
      success: false,
      message: 'Error fetching study materials',
      error: error.message,
    });
  }
});

// GET: Get study materials by course
router.get('/study-materials/course/:courseId', async (req, res) => {
  try {
    const { courseId } = req.params;

    const snapshot = await db
      .collection('studyMaterials')
      .where('course', '==', courseId)
      .where('isActive', '==', true)
      .orderBy('uploadedAt', 'desc')
      .get();

    const materials = [];
    snapshot.forEach((doc) => {
      materials.push({
        id: doc.id,
        ...doc.data(),
      });
    });

    console.log(`✅ Fetched ${materials.length} materials for course ${courseId}`);

    res.status(200).json({
      success: true,
      count: materials.length,
      materials,
    });
  } catch (error) {
    console.error('❌ Error fetching course materials:', error);
    res.status(500).json({
      success: false,
      message: 'Error fetching study materials',
      error: error.message,
    });
  }
});

// GET: Get single study material
router.get('/study-materials/:materialId', async (req, res) => {
  try {
    const { materialId } = req.params;

    const doc = await db.collection('studyMaterials').doc(materialId).get();

    if (!doc.exists) {
      return res.status(404).json({
        success: false,
        message: 'Study material not found',
      });
    }

    // Increment download count
    await doc.ref.update({
      downloadCount: admin.firestore.FieldValue.increment(1),
    });

    res.status(200).json({
      success: true,
      material: {
        id: doc.id,
        ...doc.data(),
      },
    });
  } catch (error) {
    console.error('❌ Error fetching study material:', error);
    res.status(500).json({
      success: false,
      message: 'Error fetching study material',
      error: error.message,
    });
  }
});

// DELETE: Delete study material (soft delete - mark as inactive)
router.delete('/study-materials/:materialId', async (req, res) => {
  try {
    const { materialId } = req.params;

    const doc = await db.collection('studyMaterials').doc(materialId).get();

    if (!doc.exists) {
      return res.status(404).json({
        success: false,
        message: 'Study material not found',
      });
    }

    // Soft delete
    await doc.ref.update({
      isActive: false,
      deletedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    console.log('✅ Study material deleted:', materialId);

    res.status(200).json({
      success: true,
      message: 'Study material deleted successfully',
    });
  } catch (error) {
    console.error('❌ Error deleting study material:', error);
    res.status(500).json({
      success: false,
      message: 'Error deleting study material',
      error: error.message,
    });
  }
});

// PATCH: Update study material
router.patch('/study-materials/:materialId', async (req, res) => {
  try {
    const { materialId } = req.params;
    const updateData = req.body;

    const doc = await db.collection('studyMaterials').doc(materialId).get();

    if (!doc.exists) {
      return res.status(404).json({
        success: false,
        message: 'Study material not found',
      });
    }

    // Update only allowed fields
    const allowedFields = ['title', 'description', 'isActive'];
    const sanitizedData = {};

    allowedFields.forEach((field) => {
      if (field in updateData) {
        sanitizedData[field] = updateData[field];
      }
    });

    sanitizedData.updatedAt = admin.firestore.FieldValue.serverTimestamp();

    await doc.ref.update(sanitizedData);

    console.log('✅ Study material updated:', materialId);

    res.status(200).json({
      success: true,
      message: 'Study material updated successfully',
    });
  } catch (error) {
    console.error('❌ Error updating study material:', error);
    res.status(500).json({
      success: false,
      message: 'Error updating study material',
      error: error.message,
    });
  }
});

module.exports = router;
