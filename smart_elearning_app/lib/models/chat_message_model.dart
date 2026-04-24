/// Chat message model for video learning chatbot
class ChatMessage {
  ChatMessage({
    required this.id,
    required this.content,
    required this.isUserMessage,
    required this.timestamp,
  });
  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] as String? ?? '',
        content: json['content'] as String? ?? '',
        isUserMessage: json['isUserMessage'] as bool? ?? true,
        timestamp: json['timestamp'] != null
            ? DateTime.parse(json['timestamp'] as String)
            : DateTime.now(),
      );

  /// Unique message ID
  final String id;

  /// Message content
  final String content;

  /// True if sent by user, false if sent by AI
  final bool isUserMessage;

  /// When the message was created
  final DateTime timestamp;

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'isUserMessage': isUserMessage,
        'timestamp': timestamp.toIso8601String(),
      };

  @override
  String toString() => 'ChatMessage(id: $id, isUserMessage: $isUserMessage)';
}

/// Chat session for a specific video/lesson
class ChatSession {
  ChatSession({
    required this.sessionId,
    required this.courseId,
    required this.videoTitle,
    required this.messages,
    required this.createdAt,
  });

  final String sessionId;
  final String courseId;
  final String videoTitle;
  final List<ChatMessage> messages;
  final DateTime createdAt;

  /// Add a message to the session
  void addMessage(ChatMessage message) {
    messages.add(message);
  }

  /// Get last N messages for context
  List<ChatMessage> getRecentMessages(int count) => messages.sublist(
        messages.length > count ? messages.length - count : 0,
      );
}
