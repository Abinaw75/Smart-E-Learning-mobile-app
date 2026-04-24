const express = require('express');
const { db } = require('../config/firebase');
const { verifyToken, checkRole } = require('../middleware/auth');

const router = express.Router();

// Department validation constant
const VALID_DEPARTMENTS = ['CSE', 'IT', 'AIDS', 'EEE', 'ECE', 'MECH', 'CIVIL'];

// Staff: Add a new course (creates with status=Pending)
router.post(
  '/add-course',
  verifyToken,
  checkRole(['Staff', 'Admin']),
  async (req, res) => {
    try {
      const { title, description, youtubeUrl, instructor, department } =
        req.body;

      // Validation
      if (!title || !description || !youtubeUrl || !instructor || !department) {
        return res.status(400).json({
          success: false,
          message:
            'Please provide title, description, youtubeUrl, instructor, and department.',
        });
      }

      // Validate department
      if (!VALID_DEPARTMENTS.includes(department)) {
        return res.status(400).json({
          success: false,
          message: `Invalid department. Must be one of: ${VALID_DEPARTMENTS.join(
            ', '
          )}`,
          validDepartments: VALID_DEPARTMENTS,
        });
      }

      // Create new course with status=Pending
      const course = new Course({
        title,
        description,
        youtubeUrl,
        instructor,
        department,
        createdBy: req.user.id,
        status: 'Pending', // Staff courses are pending approval
      });

      await course.save();

      res.status(201).json({
        success: true,
        message: 'Course added successfully. Awaiting admin approval.',
        course: {
          id: course._id,
          title: course.title,
          department: course.department,
          status: course.status,
          createdBy: course.createdBy,
        },
      });
    } catch (error) {
      res.status(500).json({
        success: false,
        message: 'Error adding course.',
        error: error.message,
      });
    }
  }
);

// Admin: Get all pending courses for approval
router.get(
  '/pending-courses',
  verifyToken,
  checkRole(['Admin']),
  async (req, res) => {
    try {
      const pendingCourses = await Course.find({ status: 'Pending' })
        .populate('createdBy', 'name email role')
        .sort({ createdAt: -1 });

      res.status(200).json({
        success: true,
        count: pendingCourses.length,
        courses: pendingCourses,
      });
    } catch (error) {
      res.status(500).json({
        success: false,
        message: 'Error fetching pending courses.',
        error: error.message,
      });
    }
  }
);

// Admin: Approve a course
router.put(
  '/approve-course/:id',
  verifyToken,
  checkRole(['Admin']),
  async (req, res) => {
    try {
      const { id } = req.params;
      const { approved } = req.body; // true to approve, false to reject

      const course = await Course.findById(id);
      if (!course) {
        return res.status(404).json({
          success: false,
          message: 'Course not found.',
        });
      }

      if (approved) {
        course.status = 'Approved';
        course.approvedBy = req.user.id;
        course.approvedAt = new Date();
      } else {
        course.status = 'Rejected';
        course.approvedBy = req.user.id;
        course.approvedAt = new Date();
      }

      await course.save();

      res.status(200).json({
        success: true,
        message: `Course ${approved ? 'approved' : 'rejected'} successfully.`,
        course: {
          id: course._id,
          title: course.title,
          status: course.status,
        },
      });
    } catch (error) {
      res.status(500).json({
        success: false,
        message: 'Error approving course.',
        error: error.message,
      });
    }
  }
);

// Simple Firestore Course Add (No Auth Required - for testing/setup)
router.post('/firestore/add', async (req, res) => {
  try {
    const { title, description, youtubeUrl, category, department } = req.body;

    // Validation
    if (!title || !youtubeUrl) {
      return res.status(400).json({
        success: false,
        message: 'Please provide at least title and youtubeUrl',
      });
    }

    // Add to Firestore
    const courseRef = await db.collection('courses').add({
      title: title.trim(),
      description: description?.trim() || '',
      youtubeUrl: youtubeUrl.trim(),
      category: category?.trim() || 'general',
      department: department?.trim() || 'CSE',
      createdAt: new Date(),
      updatedAt: new Date(),
    });

    res.status(201).json({
      success: true,
      message: 'Course added to Firestore successfully',
      course: {
        id: courseRef.id,
        title,
        youtubeUrl,
        category,
        department: department || 'CSE',
      },
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error adding course to Firestore',
      error: error.message,
    });
  }
});

// Student/All: Get all approved courses
router.get('/courses', async (req, res) => {
  try {
    const courses = await Course.find({ status: 'Approved' })
      .populate('createdBy', 'name email')
      .sort({ createdAt: -1 });

    res.status(200).json({
      success: true,
      count: courses.length,
      courses: courses.map((course) => ({
        id: course._id,
        title: course.title,
        description: course.description,
        youtubeUrl: course.youtubeUrl,
        instructor: course.instructor,
        department: course.department,
        rating: course.rating,
        ratingCount: course.ratingCount,
        views: course.views,
        enrollments: course.enrollments,
        createdBy: course.createdBy,
      })),
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching courses.',
      error: error.message,
    });
  }
});

// Student/All: Get courses filtered by department
router.get('/department/:dept', async (req, res) => {
  try {
    const { dept } = req.params;

    // Validate department
    if (!VALID_DEPARTMENTS.includes(dept)) {
      return res.status(400).json({
        success: false,
        message: `Invalid department. Must be one of: ${VALID_DEPARTMENTS.join(
          ', '
        )}`,
        validDepartments: VALID_DEPARTMENTS,
      });
    }

    // Fetch approved courses by department
    const courses = await Course.find({
      department: dept,
      status: 'Approved',
    })
      .populate('createdBy', 'name email')
      .sort({ createdAt: -1 });

    res.status(200).json({
      success: true,
      department: dept,
      count: courses.length,
      courses: courses.map((course) => ({
        id: course._id,
        title: course.title,
        description: course.description,
        youtubeUrl: course.youtubeUrl,
        instructor: course.instructor,
        department: course.department,
        rating: course.rating,
        ratingCount: course.ratingCount,
        views: course.views,
        enrollments: course.enrollments,
        createdBy: course.createdBy,
      })),
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching courses by department.',
      error: error.message,
    });
  }
});

// Student: View a course (increment view count)
router.put('/view-course/:id', verifyToken, async (req, res) => {
  try {
    const { id } = req.params;

    const course = await Course.findById(id);
    if (!course) {
      return res.status(404).json({
        success: false,
        message: 'Course not found.',
      });
    }

    if (course.status !== 'Approved') {
      return res.status(403).json({
        success: false,
        message: 'This course is not approved yet.',
      });
    }

    // Increment view count
    course.views += 1;
    await course.save();

    res.status(200).json({
      success: true,
      message: 'View count updated.',
      course: {
        id: course._id,
        views: course.views,
      },
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error updating view count.',
      error: error.message,
    });
  }
});

// Student: Enroll in a course (increment enrollment count)
router.put('/enroll/:id', verifyToken, checkRole(['Student']), async (req, res) => {
  try {
    const { id } = req.params;

    const course = await Course.findById(id);
    if (!course) {
      return res.status(404).json({
        success: false,
        message: 'Course not found.',
      });
    }

    if (course.status !== 'Approved') {
      return res.status(403).json({
        success: false,
        message: 'This course is not approved yet.',
      });
    }

    // Increment enrollment count
    course.enrollments += 1;
    await course.save();

    res.status(200).json({
      success: true,
      message: 'Enrolled in course successfully.',
      course: {
        id: course._id,
        title: course.title,
        enrollments: course.enrollments,
      },
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error enrolling in course.',
      error: error.message,
    });
  }
});

// Student: Rate a course
// newRating = ((rating * ratingCount) + newValue) / (ratingCount + 1)
router.put('/rate-course/:id', verifyToken, checkRole(['Student']), async (req, res) => {
  try {
    const { id } = req.params;
    const { ratingValue } = req.body;

    // Validation
    if (!ratingValue || ratingValue < 0 || ratingValue > 5) {
      return res.status(400).json({
        success: false,
        message: 'Please provide a valid rating value between 0 and 5.',
      });
    }

    const course = await Course.findById(id);
    if (!course) {
      return res.status(404).json({
        success: false,
        message: 'Course not found.',
      });
    }

    if (course.status !== 'Approved') {
      return res.status(403).json({
        success: false,
        message: 'This course is not approved yet.',
      });
    }

    // Calculate new rating
    const newRating =
      (course.rating * course.ratingCount + ratingValue) /
      (course.ratingCount + 1);

    course.rating = Math.round(newRating * 10) / 10; // Round to 1 decimal place
    course.ratingCount += 1;
    await course.save();

    res.status(200).json({
      success: true,
      message: 'Course rated successfully.',
      course: {
        id: course._id,
        title: course.title,
        rating: course.rating,
        ratingCount: course.ratingCount,
      },
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error rating course.',
      error: error.message,
    });
  }
});

// GET: Fetch study materials (from Firestore study_material_files collection)
router.get('/resources', async (req, res) => {
  try {
    const { department } = req.query;
    
    let query = db.collection('study_material_files');
    
    // If department is specified, filter by department only (no composite index needed for single field)
    if (department) {
      query = query.where('department', '==', department);
    }
    
    const snapshot = await query.get();
    
    const resources = [];
    snapshot.forEach((doc) => {
      const data = doc.data();
      // Filter out inactive materials in code
      if (data.isActive !== false) { // Include if isActive is not explicitly false
        resources.push({
          id: doc.id,
          ...data,
        });
      }
    });
    
    // Sort in memory by uploadedAt instead of in Firestore
    resources.sort((a, b) => {
      const aTime = a.uploadedAt?.toMillis?.() || 0;
      const bTime = b.uploadedAt?.toMillis?.() || 0;
      return bTime - aTime; // Descending order
    });
    
    console.log(`✅ Fetched ${resources.length} study materials${department ? ` for department ${department}` : ''}`);
    
    res.status(200).json({
      success: true,
      resources: resources,
      count: resources.length,
    });
  } catch (error) {
    console.error('❌ Error fetching resources:', error);
    res.status(500).json({
      success: false,
      message: 'Error fetching study materials',
      error: error.message,
    });
  }
});

module.exports = router;
