import 'package:flutter/material.dart';
import '../models/chat_message_model.dart';
import '../services/ai_chat_service.dart';

/// Video Learning Chatbot Widget
/// Allows students to ask questions about the video content
class VideoChatBot extends StatefulWidget {
  const VideoChatBot({
    required this.videoTitle,
    required this.videoDescription,
    this.courseContext = '',
    this.apiKey,
    super.key,
  });

  /// Title of the video being watched
  final String videoTitle;

  /// Video description or transcript
  final String videoDescription;

  /// Additional context about the course
  final String courseContext;

  /// OpenAI API key (optional)
  final String? apiKey;

  @override
  State<VideoChatBot> createState() => _VideoChatBotState();
}

class _VideoChatBotState extends State<VideoChatBot> {
  late ChatSession _chatSession;
  final TextEditingController _messageController = TextEditingController();
  bool _isLoading = false;
  late ScrollController _scrollController;
  List<String> _suggestedQuestions = [];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _initializeChat();
  }

  void _initializeChat() {
    _chatSession = ChatSession(
      sessionId: DateTime.now().millisecondsSinceEpoch.toString(),
      courseId: 'video_${widget.videoTitle.hashCode}',
      videoTitle: widget.videoTitle,
      messages: [],
      createdAt: DateTime.now(),
    );

    // Add welcome message
    _chatSession.addMessage(
      ChatMessage(
        id: '1',
        content: 'Hello! 👋 I\'m your learning assistant. Feel free to ask any '
            'questions about this video. What would you like to know?',
        isUserMessage: false,
        timestamp: DateTime.now(),
      ),
    );

    // Load suggested questions
    _loadSuggestedQuestions();
  }

  Future<void> _loadSuggestedQuestions() async {
    try {
      final questions = await AIChatService.generateSuggestedQuestions(
        videoTitle: widget.videoTitle,
        videoDescription: widget.videoDescription,
        apiKey: widget.apiKey,
      );
      setState(
        () => _suggestedQuestions = questions,
      );
    } on Exception catch (e, stackTrace) {
      debugPrint('Error loading suggested questions: $e\nStack: $stackTrace');
    }
  }

  Future<void> _sendMessage(
    String userMessage,
  ) async {
    if (userMessage.trim().isEmpty) {
      return;
    }

    // Add user message to chat
    final userChatMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: userMessage,
      isUserMessage: true,
      timestamp: DateTime.now(),
    );

    _chatSession.addMessage(userChatMessage);
    _messageController.clear();

    setState(() => _isLoading = true);

    try {
      // Get AI response
      final aiResponse = await AIChatService.askVideoQuestion(
        videoTitle: widget.videoTitle,
        videoDescription: widget.videoDescription,
        userQuestion: userMessage,
        courseContext: widget.courseContext,
        apiKey: widget.apiKey,
      );

      final aiMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: aiResponse,
        isUserMessage: false,
        timestamp: DateTime.now(),
      );

      _chatSession.addMessage(aiMessage);

      setState(() => _isLoading = false);

      // Scroll to bottom
      _scrollToBottom();
    } on Exception catch (e, stackTrace) {
      setState(() => _isLoading = false);
      debugPrint('Error in message sending: $e\nStack: $stackTrace');
      _showError('Error getting response: $e');
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
        children: [
          // Chat header
          Container(
            color: Colors.black87,
            padding: const EdgeInsets.all(12),
            child: const Row(
              children: [
                Icon(Icons.chat_bubble_outline, color: Colors.red),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Ask about this video',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Messages list
          Expanded(
            child: _chatSession.messages.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(12),
                    itemCount: _chatSession.messages.length,
                    itemBuilder: (context, index) {
                      final message = _chatSession.messages[index];
                      return _buildMessageBubble(message);
                    },
                  ),
          ),

          // Suggested questions (if available)
          if (_suggestedQuestions.isNotEmpty &&
              _chatSession.messages.length <= 1)
            _buildSuggestedQuestions(),

          // Loading indicator
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
                    strokeWidth: 2,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Thinking...',
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                ],
              ),
            ),

          // Input field
          Container(
            color: Colors.black87,
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    enabled: !_isLoading,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Ask a question...',
                      hintStyle: TextStyle(color: Colors.grey[600]),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Colors.red),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: Colors.grey[700]!,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Colors.red),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    onSubmitted: (value) {
                      if (value.isNotEmpty) {
                        _sendMessage(
                          value,
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton.small(
                  onPressed: _isLoading
                      ? null
                      : () => _sendMessage(_messageController.text),
                  backgroundColor: Colors.red,
                  child: const Icon(Icons.send, size: 18),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _buildEmptyState() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.chat_bubble_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Welcome to Video Q&A',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ask any questions about the video content',
              style: TextStyle(color: Colors.grey[500]),
            ),
          ],
        ),
      );

  Widget _buildMessageBubble(ChatMessage message) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Align(
          alignment: message.isUserMessage
              ? Alignment.centerRight
              : Alignment.centerLeft,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.8,
            ),
            decoration: BoxDecoration(
              color: message.isUserMessage ? Colors.red : Colors.grey[800],
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: message.isUserMessage
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Text(
                  message.content,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(message.timestamp),
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _buildSuggestedQuestions() => Container(
        color: Colors.black54,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Suggested questions:',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            ..._suggestedQuestions.map((question) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: InkWell(
                    onTap: () => _sendMessage(question),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        '• $question',
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 13,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ),
                )),
          ],
        ),
      );

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inSeconds < 60) {
      return 'just now';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else {
      return '${diff.inDays}d ago';
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
