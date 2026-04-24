import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

/// WebSocket Client Service for Real-time Communication
/// Handles all WebSocket operations between Flutter app and backend
class WebSocketService {

  factory WebSocketService({String serverUrl = 'http://localhost:5000'}) {
    _instance.serverUrl = serverUrl;
    return _instance;
  }

  WebSocketService._internal() : serverUrl = 'http://localhost:5000';
  static final WebSocketService _instance = WebSocketService._internal();
  late io.Socket _socket;

  late String serverUrl;
  bool _isConnected = false;
  final StreamController<Map<String, dynamic>> _messageController =
      StreamController.broadcast();

  Stream<Map<String, dynamic>> get messageStream => _messageController.stream;

  // Named events for better organization
  static const String userJoin = 'user:join';
  static const String userActivity = 'user:activity';
  static const String userOffline = 'user:offline';
  static const String sessionProgress = 'session:progress';
  static const String sessionUpdated = 'session:updated';
  static const String quizAnswer = 'quiz:answer';
  static const String quizAnswerRecorded = 'quiz:answer-recorded';
  static const String quizSubmit = 'quiz:submit';
  static const String quizCompleted = 'quiz:completed';
  static const String quizSelfCompleted = 'quiz:self-completed';
  static const String announcementNew = 'announcement:new';
  static const String courseAnnounce = 'course:announce';
  static const String messageSend = 'message:send';
  static const String messageNew = 'message:new';
  static const String leaderboardRequest = 'leaderboard:request';
  static const String leaderboardData = 'leaderboard:data';
  static const String notificationSubscribe = 'notification:subscribe';
  static const String notificationReceived = 'notification:received';

  /// Initialize WebSocket connection
  Future<void> connect() async {
    try {
      if (_isConnected) {
        debugPrint('⚠️ WebSocket already connected');
        return;
      }

      _socket = io.io(
        serverUrl,
        io.OptionBuilder()
          ..setTransports(['websocket'])
          ..disableAutoConnect()
          ..build(),
      );

      _setupEventHandlers();
      _socket.connect();

      // Wait for connection
      await _waitForConnection();

      debugPrint('✅ WebSocket connected to $serverUrl');
    } catch (e) {
      debugPrint('❌ WebSocket connection failed: $e');
      rethrow;
    }
  }

  /// Wait for connection to be established
  Future<void> _waitForConnection() async {
    var attempts = 0;
    const maxAttempts = 30;

    while (!_isConnected && attempts < maxAttempts) {
      await Future.delayed(const Duration(milliseconds: 100));
      attempts++;
    }

    if (!_isConnected) {
      throw Exception('Failed to connect to WebSocket server');
    }
  }

  /// Setup event handlers
  void _setupEventHandlers() {
    _socket
      ..onConnect((_) {
        debugPrint('✅ WebSocket connected');
        _isConnected = true;
        _messageController
            .add({'type': 'connected', 'timestamp': DateTime.now()});
      })
      ..onConnectError((error) {
        debugPrint('❌ WebSocket connection error: $error');
        _isConnected = false;
      })
      ..onError((error) {
        debugPrint('❌ WebSocket error: $error');
        _messageController
            .add({'type': 'error', 'error': error.toString()});
      })
      ..onDisconnect((_) {
        debugPrint('⚠️ WebSocket disconnected');
        _isConnected = false;
        _messageController
            .add({'type': 'disconnected', 'timestamp': DateTime.now()});
      });
  }

  /// User Management
  void joinCourse({required String userId, required String courseId}) {
    if (!_isConnected) {
      debugPrint('⚠️ WebSocket not connected, cannot join course');
      return;
    }

    _socket.emit(userJoin, {
      'userId': userId,
      'courseId': courseId,
    });

    debugPrint('📤 Sent user:join event for user $userId in course $courseId');
  }

  void recordActivity({required String userId}) {
    if (!_isConnected) {
      return;
    }

    _socket.emit(userActivity, {'userId': userId});
  }

  void leaveCourse({required String userId, required String courseId}) {
    if (!_isConnected) {
      return;
    }

    _socket.emit('user:leave', {
      'userId': userId,
      'courseId': courseId,
    });

    debugPrint('📤 Sent user:leave event for user $userId');
  }

  /// Course Updates
  void announceInCourse({
    required String courseId,
    required String title,
    required String message,
    required String senderId,
    required String senderName,
  }) {
    if (!_isConnected) {
      debugPrint('⚠️ WebSocket not connected, cannot announce');
      return;
    }

    _socket.emit(courseAnnounce, {
      'courseId': courseId,
      'title': title,
      'message': message,
      'senderId': senderId,
      'senderName': senderName,
    });

    debugPrint('📤 Sent announcement in course $courseId');
  }

  void onAnnouncementNew(Function(Map<String, dynamic>) callback) {
    _socket.on(announcementNew, (data) {
      debugPrint('📥 Received new announcement: ${data['title']}');
      callback(Map<String, dynamic>.from(data));
    });
  }

  /// Session Updates
  void updateSessionProgress({
    required String userId,
    required String sessionId,
    required String courseId,
    required int videoPlaybackTime,
    required int videoTotalTime,
    required String completionStatus,
  }) {
    if (!_isConnected) {
      debugPrint('⚠️ WebSocket not connected, cannot update session');
      return;
    }

    _socket.emit(sessionProgress, {
      'userId': userId,
      'sessionId': sessionId,
      'courseId': courseId,
      'videoPlaybackTime': videoPlaybackTime,
      'videoTotalTime': videoTotalTime,
      'completionStatus': completionStatus,
    });

    debugPrint(
      '📤 Sent session progress update for session $sessionId at '
      '$videoPlaybackTime/$videoTotalTime',
    );
  }

  void onSessionUpdated(Function(Map<String, dynamic>) callback) {
    _socket.on(sessionUpdated, (data) {
      debugPrint('📥 Received session update');
      callback(Map<String, dynamic>.from(data));
    });
  }

  void onSessionSelfUpdated(Function(Map<String, dynamic>) callback) {
    _socket.on('session:self-updated', (data) {
      debugPrint('📥 Received self session update');
      callback(Map<String, dynamic>.from(data));
    });
  }

  /// Quiz Updates
  void submitQuizAnswer({
    required String quizSessionId,
    required String userId,
    required String courseId,
    required int questionIndex,
    required String answer,
  }) {
    if (!_isConnected) {
      debugPrint('⚠️ WebSocket not connected, cannot submit answer');
      return;
    }

    _socket.emit(quizAnswer, {
      'quizSessionId': quizSessionId,
      'userId': userId,
      'courseId': courseId,
      'questionIndex': questionIndex,
      'answer': answer,
    });

    debugPrint(
      '📤 Sent quiz answer for question $questionIndex in quiz '
      '$quizSessionId',
    );
  }

  void onQuizAnswerRecorded(Function(Map<String, dynamic>) callback) {
    _socket.on(quizAnswerRecorded, (data) {
      debugPrint('📥 Quiz answer recorded');
      callback(Map<String, dynamic>.from(data));
    });
  }

  void submitQuiz({
    required String quizSessionId,
    required String userId,
    required String courseId,
    required int score,
    required List<Map<String, dynamic>> answers,
  }) {
    if (!_isConnected) {
      debugPrint('⚠️ WebSocket not connected, cannot submit quiz');
      return;
    }

    _socket.emit(quizSubmit, {
      'quizSessionId': quizSessionId,
      'userId': userId,
      'courseId': courseId,
      'score': score,
      'answers': answers,
    });

    debugPrint(
      '📤 Sent quiz submission for quiz $quizSessionId with score $score',
    );
  }

  void onQuizCompleted(Function(Map<String, dynamic>) callback) {
    _socket.on(quizCompleted, (data) {
      debugPrint('📥 Quiz completed by another user');
      callback(Map<String, dynamic>.from(data));
    });
  }

  void onQuizSelfCompleted(Function(Map<String, dynamic>) callback) {
    _socket.on(quizSelfCompleted, (data) {
      debugPrint('📥 Your quiz has been completed');
      callback(Map<String, dynamic>.from(data));
    });
  }

  /// Leaderboard
  void requestLeaderboard({
    required String courseId,
    int limit = 20,
  }) {
    if (!_isConnected) {
      debugPrint('⚠️ WebSocket not connected, cannot request leaderboard');
      return;
    }

    _socket.emit(leaderboardRequest, {
      'courseId': courseId,
      'limit': limit,
    });

    debugPrint('📤 Requested leaderboard for course $courseId');
  }

  void onLeaderboardData(Function(Map<String, dynamic>) callback) {
    _socket.on(leaderboardData, (data) {
      debugPrint('📥 Leaderboard data received');
      callback(Map<String, dynamic>.from(data));
    });
  }

  /// Messaging
  void sendMessage({
    required String userId,
    required String courseId,
    required String userName,
    required String message,
    String messageType = 'text',
  }) {
    if (!_isConnected) {
      debugPrint('⚠️ WebSocket not connected, cannot send message');
      return;
    }

    _socket.emit(messageSend, {
      'userId': userId,
      'courseId': courseId,
      'userName': userName,
      'message': message,
      'messageType': messageType,
    });

    debugPrint('📤 Sent message in course $courseId');
  }

  void onNewMessage(Function(Map<String, dynamic>) callback) {
    _socket.on(messageNew, (data) {
      debugPrint('📥 New message received');
      callback(Map<String, dynamic>.from(data));
    });
  }

  /// Notifications
  void subscribeToNotifications({required String userId}) {
    if (!_isConnected) {
      debugPrint(
        '⚠️ WebSocket not connected, cannot subscribe to notifications',
      );
      return;
    }

    _socket.emit(notificationSubscribe, {'userId': userId});

    debugPrint('📤 Subscribed to notifications for user $userId');
  }

  void onNotificationReceived(Function(Map<String, dynamic>) callback) {
    _socket.on(notificationReceived, (data) {
      debugPrint('📥 Notification received');
      callback(Map<String, dynamic>.from(data));
    });
  }

  /// Generic event listeners
  void on(String eventName, Function(dynamic) callback) {
    _socket.on(eventName, (data) {
      debugPrint('📥 Event received: $eventName');
      callback(data);
    });
  }

  void emit(String eventName, Map<String, dynamic> data) {
    if (!_isConnected) {
      debugPrint('⚠️ WebSocket not connected, cannot emit $eventName');
      return;
    }

    _socket.emit(eventName, data);
    debugPrint('📤 Emitted event: $eventName');
  }

  /// Check if connected
  bool get isConnected => _isConnected;

  /// Disconnect WebSocket
  Future<void> disconnect() async {
    if (_isConnected) {
      _socket.disconnect();
      _isConnected = false;
      debugPrint('📴 WebSocket disconnected');
    }
  }

  /// Cleanup resources
  void dispose() {
    _messageController.close();
    disconnect();
    debugPrint('🗑️ WebSocket service disposed');
  }
}
