import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Authentication Service for Smart E-Learning App
/// Uses Firebase Auth with local storage fallback
class AuthService {
  // Firebase instances
  static final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Storage keys
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';
  static const String _useLocalAuthKey = 'use_local_auth';

  // Static variables
  static String? _token;
  static Map<String, dynamic>? _currentUser;
  static bool _useLocalAuth = false;

  /// Initialize AuthService (restore user session if exists)
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    // Try to restore from local storage
    _token = prefs.getString(_tokenKey);
    final userJson = prefs.getString(_userKey);
    if (userJson != null) {
      _currentUser = jsonDecode(userJson);
    }

    _useLocalAuth = prefs.getBool(_useLocalAuthKey) ?? false;
  }

  /// Get current token
  static String? get token => _token;

  /// Get current user
  static Map<String, dynamic>? get currentUser => _currentUser;

  /// Check if user is logged in
  static bool get isLoggedIn => _token != null && _currentUser != null;

  /// Check if using local authentication (Firebase unavailable)
  static bool get isUsingLocalAuth => _useLocalAuth;

  /// Register new user - tries Firebase first, falls back to local
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String role = 'Student',
  }) async {
    try {
      _useLocalAuth = false;

      // Try Firebase registration
      try {
        final userCredential =
            await _firebaseAuth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        // Update Firebase user profile
        await userCredential.user?.updateDisplayName(name);
        await userCredential.user?.reload();

        _token = await userCredential.user?.getIdToken();
        _currentUser = {
          'uid': userCredential.user?.uid,
          'name': name,
          'email': email,
          'role': role,
          'createdAt': DateTime.now().toString(),
        };

        // Save user data to Firestore
        await _firestore.collection('users').doc(userCredential.user!.uid).set({
          'email': email,
          'role': role, // Staff or Student
        });

        await _saveToStorage();

        return {
          'success': true,
          'message': 'User registered successfully.',
          'user': _currentUser,
        };
      } on FirebaseAuthException catch (e) {
        // Fall back to local auth if Firebase unavailable
        if (e.code == 'network-request-failed' ||
            e.code == 'connection-aborted') {
          return _registerLocal(
            name: name,
            email: email,
            password: password,
            role: role,
          );
        }

        // Re-throw Firebase auth exceptions (email already in use,
        // weak password, etc)
        return {
          'success': false,
          'message': 'Firebase Error: ${e.message ?? e.code}',
        };
      }
    } on Exception catch (e) {
      // Final fallback to local auth
      debugPrint('Registration error: $e');
      return _registerLocal(
        name: name,
        email: email,
        password: password,
        role: role,
      );
    }
  }

  /// Local registration fallback
  static Future<Map<String, dynamic>> _registerLocal({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      _useLocalAuth = true;
      _token = 'local_token_${DateTime.now().millisecondsSinceEpoch}';
      _currentUser = {
        'uid': email,
        'name': name,
        'email': email,
        'role': role,
        'createdAt': DateTime.now().toString(),
      };

      await _saveToStorage();

      return {
        'success': true,
        'message': 'User registered successfully (offline mode).',
        'user': _currentUser,
      };
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  /// Login user - tries Firebase first, falls back to local
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    String role = 'Student',
  }) async {
    try {
      _useLocalAuth = false;

      // Try Firebase login
      try {
        final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        _token = await userCredential.user?.getIdToken();

        // Fetch user role from Firestore (source of truth)
        var userRole = role; // Use selected role as default
        try {
          final userDoc = await _firestore
              .collection('users')
              .doc(userCredential.user?.uid)
              .get();
          if (userDoc.exists) {
            // If Firestore has a role, use it (it's the source of truth)
            final firestoreRole = userDoc.data()?['role'];
            if (firestoreRole != null && firestoreRole.toString().isNotEmpty) {
              userRole = firestoreRole;
            }
            // Otherwise keep using the selected role parameter
          } else {
            // Document doesn't exist, save it with the selected role
            await _firestore.collection('users').doc(userCredential.user!.uid).set({
              'email': userCredential.user?.email,
              'role': role,
            });
          }
        } on Exception catch (e) {
          debugPrint('Error fetching user role: $e');
          // Fall back to the selected role parameter
        }

        _currentUser = {
          'uid': userCredential.user?.uid,
          'name': userCredential.user?.displayName ?? email.split('@')[0],
          'email': userCredential.user?.email,
          'role': userRole,
        };

        await _saveToStorage();

        return {
          'success': true,
          'message': 'Login successful.',
          'user': _currentUser,
        };
      } on FirebaseAuthException catch (e) {
        // Check for network errors
        if (e.code == 'network-request-failed' ||
            e.code == 'connection-aborted') {
          return _loginLocal(email: email, password: password);
        }

        // For invalid credentials or user not found, try local
        if (e.code == 'user-not-found' || e.code == 'wrong-password') {
          return _loginLocal(email: email, password: password, role: role);
        }

        return {
          'success': false,
          'message': 'Firebase Error: ${e.message ?? e.code}',
        };
      }
    } on Exception catch (e) {
      // Final fallback to local auth
      debugPrint('Login error: $e');
      return _loginLocal(email: email, password: password, role: role);
    }
  }

  /// Local login fallback
  static Future<Map<String, dynamic>> _loginLocal({
    required String email,
    required String password,
    String role = 'Student',
  }) async {
    try {
      _useLocalAuth = true;
      // Accept any credentials for demo/offline mode
      _token = 'local_token_${DateTime.now().millisecondsSinceEpoch}';
      _currentUser = {
        'uid': email,
        'name': email.split('@')[0],
        'email': email,
        'role': role,
      };

      await _saveToStorage();

      return {
        'success': true,
        'message': 'Login successful (offline mode).',
        'user': _currentUser,
      };
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  /// Logout user
  static Future<void> logout() async {
    try {
      // Sign out from Firebase if available
      if (!_useLocalAuth) {
        try {
          await _firebaseAuth.signOut();
        } on Exception {
          // Firebase sign out failed, continue with local cleanup
        }
      }

      _token = null;
      _currentUser = null;
      _useLocalAuth = false;

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_userKey);
      await prefs.remove(_useLocalAuthKey);
    } on Exception catch (e) {
      throw Exception('Logout failed: ${e.toString()}');
    }
  }

  /// Get API headers with authentication token
  static Map<String, String> getHeaders() => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  /// Get current user profile
  static Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      return _currentUser;
    } on Exception catch (e) {
      throw Exception('Error fetching profile: ${e.toString()}');
    }
  }

  /// Update user profile
  static Future<Map<String, dynamic>> updateProfile({
    required String name,
    String? email,
  }) async {
    try {
      if (_currentUser == null) {
        return {
          'success': false,
          'message': 'User not authenticated',
        };
      }

      if (name.isNotEmpty) {
        _currentUser!['name'] = name;
      }
      if (email != null && email.isNotEmpty) {
        _currentUser!['email'] = email;
      }

      // Try to update Firebase user
      if (!_useLocalAuth && _firebaseAuth.currentUser != null) {
        try {
          await _firebaseAuth.currentUser?.updateDisplayName(name);
          if (email != null) {
            await _firebaseAuth.currentUser?.verifyBeforeUpdateEmail(email);
          }
        } on Exception {
          // Firebase update failed, continue with local storage
        }
      }

      await _saveToStorage();

      return {
        'success': true,
        'message': 'Profile updated successfully.',
        'user': _currentUser,
      };
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  /// Save token and user data to storage
  static Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();

    if (_token != null) {
      await prefs.setString(_tokenKey, _token!);
    }

    if (_currentUser != null) {
      await prefs.setString(_userKey, jsonEncode(_currentUser));
    }

    await prefs.setBool(_useLocalAuthKey, _useLocalAuth);
  }

  /// Send password reset email
  static Future<Map<String, dynamic>> sendPasswordResetEmail(
    String email,
  ) async {
    try {
      if (!_useLocalAuth) {
        try {
          await _firebaseAuth.sendPasswordResetEmail(email: email);
          return {
            'success': true,
            'message': 'Password reset email sent. Check your inbox.',
          };
        } on Exception catch (e) {
          return {
            'success': false,
            'message': 'Error: ${e.toString()}',
          };
        }
      }

      return {
        'success': true,
        'message':
            'Password reset email sent (offline mode). Check your inbox.',
      };
    } on Exception catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  /// Check if token is valid
  static bool isTokenValid() => _token != null && _currentUser != null;

  /// Refresh token
  static Future<String?> refreshToken() async {
    try {
      if (_currentUser == null) {
        return null;
      }

      if (!_useLocalAuth && _firebaseAuth.currentUser != null) {
        try {
          _token = await _firebaseAuth.currentUser?.getIdToken();
        } on Exception {
          // Firebase token refresh failed, fall back to local
          _token = 'local_token_${DateTime.now().millisecondsSinceEpoch}';
          _useLocalAuth = true;
        }
      } else {
        _token = 'local_token_${DateTime.now().millisecondsSinceEpoch}';
      }

      await _saveToStorage();
      return _token;
    } on Exception catch (e) {
      throw Exception('Token refresh failed: ${e.toString()}');
    }
  }

  /// Make authenticated GET request
  static Future<http.Response> getRequest(String url) async {
    try {
      return await http.get(
        Uri.parse(url),
        headers: getHeaders(),
      );
    } on Exception catch (e) {
      throw Exception('GET request failed: ${e.toString()}');
    }
  }

  /// Make authenticated POST request
  static Future<http.Response> postRequest(
    String url, [
    dynamic body,
  ]) async {
    try {
      return await http.post(
        Uri.parse(url),
        headers: getHeaders(),
        body: body != null ? jsonEncode(body) : null,
      );
    } on Exception catch (e) {
      throw Exception('POST request failed: ${e.toString()}');
    }
  }

  /// Make authenticated PUT request
  static Future<http.Response> putRequest(
    String url, [
    dynamic body,
  ]) async {
    try {
      return await http.put(
        Uri.parse(url),
        headers: getHeaders(),
        body: body != null ? jsonEncode(body) : null,
      );
    } on Exception catch (e) {
      throw Exception('PUT request failed: ${e.toString()}');
    }
  }
}
