import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/student_video_chatbot_service.dart';
import '../../services/video_analysis_service.dart';
import '../../widgets/chat_widgets.dart';

class VideoStudentChatbotScreen extends StatefulWidget {

  const VideoStudentChatbotScreen({
    required this.videoTitle,
    required this.videoDescription,
    required this.courseId,
    super.key,
  });
  final String videoTitle;
  final String videoDescription;
  final String courseId;

  @override
  State<VideoStudentChatbotScreen> createState() =>
      _VideoStudentChatbotScreenState();
}

class _VideoStudentChatbotScreenState extends State<VideoStudentChatbotScreen> {
  final List<Map<String, dynamic>> _chatMessages = [];
  bool _isLoading = false;
  late SharedPreferences _prefs;
  bool _prefsInitialized = false;
  Map<String, dynamic>? _videoAnalysis;
  bool _analyzing = true;

  @override
  void initState() {
    super.initState();
    _initializePrefs();
  }

  Future<void> _initializePrefs() async {
    _prefs = await SharedPreferences.getInstance();
    _prefsInitialized = true;
    await _loadChatHistory();
    
    // ✅ Analyze video in background
    await _analyzeVideo();
  }

  Future<void> _analyzeVideo() async {
    try {
      final analysis = await VideoAnalysisService.analyzeVideo(
        videoTitle: widget.videoTitle,
        videoDescription: widget.videoDescription,
        courseTitle: widget.courseId,
      );
      
      if (mounted) {
        setState(() {
          _videoAnalysis = analysis;
          _analyzing = false;
        });
      }
    } on Exception catch (e) {
      debugPrint('Video analysis error: $e');
      if (mounted) {
        setState(() {
          _analyzing = false;
        });
      }
    }
  }

  Future<void> _loadChatHistory() async {
    try {
      final saved =
          _prefs.getStringList('chat_${widget.courseId}') ?? [];
      if (mounted) {
        setState(() {
          _chatMessages.clear();
          for (final msg in saved) {
            _chatMessages.add(jsonDecode(msg));
          }
        });
      }
    } on Exception catch (e) {
      debugPrint('Error loading chat history: $e');
    }
  }

  Future<void> _saveChatHistory() async {
    if (!_prefsInitialized) {
      return;
    }
    try {
      final messages = _chatMessages
          .map(jsonEncode)
          .toList();
      await _prefs.setStringList('chat_${widget.courseId}', messages);
    } on Exception catch (e) {
      debugPrint('Error saving chat history: $e');
    }
  }

  Future<void> _sendMessage(String userMessage) async {
    if (userMessage.trim().isEmpty) {
      return;
    }

    // Add user message to chat
    setState(() {
      _chatMessages.add({
        'message': userMessage,
        'isUser': true,
        'timestamp': DateTime.now().toIso8601String(),
      });
      _isLoading = true;
    });

    await _saveChatHistory();

    // Get AI response from backend
    try {
      // Build chat history from existing messages (excluding current user message)
      // Only take the user and assistant messages that came before this one
      final allHistory = <Map<String, String>>[];
      for (var i = 0; i < _chatMessages.length - 1; i++) {
        // Skip the last message (which is the one we just added)
        final msg = _chatMessages[i];
        allHistory.add({
          'role': msg['isUser'] == true ? 'user' : 'assistant',
          'content': msg['message'] as String? ?? '',
        });
      }

      final aiResponse =
          await StudentVideoChatabotService.getAIResponse(
        courseId: widget.courseId,
        videoTitle: widget.videoTitle,
        videoDescription: widget.videoDescription,
        studentQuestion: userMessage,
        chatHistory: allHistory,
      );

      if (mounted) {
        setState(() {
          _chatMessages.add({
            'message': aiResponse,
            'isUser': false,
            'timestamp': DateTime.now().toIso8601String(),
          });
          _isLoading = false;
        });
      }

      await _saveChatHistory();
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _clearChat() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Chat'),
        content: const Text(
            'Are you sure you want to clear all chat messages?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              setState(_chatMessages.clear);
              await _saveChatHistory();
              if (mounted && context.mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
        title: const Text('Questions & Doubts'),
        elevation: 1,
        actions: [
          if (_chatMessages.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _clearChat,
              tooltip: 'Clear chat',
            ),
        ],
      ),
      body: Column(
        children: [
          // Display video context
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.blue.shade50,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Asking about: ${widget.videoTitle}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                if (_analyzing)
                  Row(
                    children: [
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Analyzing video...',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  )
                else if (_videoAnalysis != null)
                  Text(
                    '✅ Video analyzed: ${_videoAnalysis!['summary']}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  )
                else
                  Text(
                    'Get AI-powered help understanding this video. Ask any '
                    'questions about the content!',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                    ),
                  ),
              ],
            ),
          ),

          // Chat messages
          Expanded(
            child: _chatMessages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.question_answer_outlined,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No messages yet',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ask a question about the video below',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    reverse: true,
                    itemCount: _isLoading
                        ? _chatMessages.length + 1
                        : _chatMessages.length,
                    itemBuilder: (context, index) {
                      if (_isLoading && index == 0) {
                        return const ChatLoadingBubble();
                      }

                      final msgIndex = _isLoading
                          ? index - 1
                          : index;
                      final msg = _chatMessages[
                          _chatMessages.length - 1 - msgIndex];

                      return ChatBubble(
                        message: msg['message'] as String,
                        isUser: msg['isUser'] as bool,
                        timestamp: DateTime.parse(
                            msg['timestamp'] as String),
                      );
                    },
                  ),
          ),

          // Input field
          ChatInputField(
            onSend: _sendMessage,
            isLoading: _isLoading,
          ),
        ],
      ),
    );
}
