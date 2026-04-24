const express = require('express');
const { auth, db } = require('../config/firebase');
const { verifyToken } = require('../middleware/auth');

const router = express.Router();

// Register endpoint
router.post('/register', async (req, res) => {
  try {
    const { name, email, password, role } = req.body;

    // Validation
    if (!name || !email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Please provide name, email, and password.',
      });
    }

    // Create user in Firebase Auth
    const userRecord = await auth.createUser({
      email,
      password,
      displayName: name,
    });

    // Store additional user data in Firestore
    await db.collection('users').doc(userRecord.uid).set({
      uid: userRecord.uid,
      name,
      email,
      role: role || 'Student',
      createdAt: new Date(),
      updatedAt: new Date(),
    });

    // Generate custom token for immediate login
    const customToken = await auth.createCustomToken(userRecord.uid);

    res.status(201).json({
      success: true,
      message: 'User registered successfully.',
      token: customToken,
      user: {
        uid: userRecord.uid,
        name,
        email,
        role: role || 'Student',
      },
    });
  } catch (error) {
    let message = 'Error registering user.';
    if (error.code === 'auth/email-already-exists') {
      message = 'User already exists with this email.';
    }
    
    res.status(400).json({
      success: false,
      message,
      error: error.message,
    });
  }
});

// Login endpoint
router.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body;

    // Validation
    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Please provide email and password.',
      });
    }

    // Get user by email
    const userRecord = await auth.getUserByEmail(email);

    // Fetch user data from Firestore
    const userDoc = await db.collection('users').doc(userRecord.uid).get();

    if (!userDoc.exists) {
      return res.status(401).json({
        success: false,
        message: 'User data not found.',
      });
    }

    // Create custom token
    const customToken = await auth.createCustomToken(userRecord.uid);

    const userData = userDoc.data();

    res.status(200).json({
      success: true,
      message: 'Login successful.',
      token: customToken,
      user: {
        uid: userRecord.uid,
        name: userData.name,
        email: userData.email,
        role: userData.role,
      },
    });
  } catch (error) {
    let message = 'Invalid email or password.';
    if (error.code === 'auth/user-not-found') {
      message = 'User not found.';
    }
    
    res.status(401).json({
      success: false,
      message,
      error: error.message,
    });
  }
});

// Get current user profile (protected route)
router.get('/profile', verifyToken, async (req, res) => {
  try {
    const userDoc = await db.collection('users').doc(req.user.uid).get();

    if (!userDoc.exists) {
      return res.status(404).json({
        success: false,
        message: 'User not found.',
      });
    }

    const userData = userDoc.data();

    res.status(200).json({
      success: true,
      user: {
        uid: userData.uid,
        name: userData.name,
        email: userData.email,
        role: userData.role,
        createdAt: userData.createdAt,
      },
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching profile.',
      error: error.message,
    });
  }
});

// Update user profile
router.put('/profile', verifyToken, async (req, res) => {
  try {
    const { name, email } = req.body;
    const userId = req.user.uid;

    // Update Firebase Auth
    if (name || email) {
      const updateData = {};
      if (name) updateData.displayName = name;
      if (email) updateData.email = email;

      await auth.updateUser(userId, updateData);
    }

    // Update Firestore
    const updatePayload = {
      updatedAt: new Date(),
    };

    if (name) updatePayload.name = name;
    if (email) updatePayload.email = email;

    await db.collection('users').doc(userId).update(updatePayload);

    const updatedDoc = await db.collection('users').doc(userId).get();
    const userData = updatedDoc.data();

    res.status(200).json({
      success: true,
      message: 'Profile updated successfully.',
      user: userData,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error updating profile.',
      error: error.message,
    });
  }
});

// Logout endpoint (client-side mainly, but good to have)
router.post('/logout', verifyToken, async (req, res) => {
  try {
    res.status(200).json({
      success: true,
      message: 'Logout successful.',
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error logging out.',
      error: error.message,
    });
  }
});

module.exports = router;

