// AI Chatbot Service for answering questions about videos
class ChatMessage {
  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
}

class AIChatbotService {
  // Generate contextual AI responses based on video topic and user question
  static Future<String> getAIResponse({
    required String userQuestion,
    required String videoTitle,
    required String videoDescription,
  }) async {
    // Simulate AI response generation with intelligent answers
    await Future.delayed(const Duration(milliseconds: 800));

    // Extract keywords from the question
    final lowerQuestion = userQuestion.toLowerCase();
    final lowerTitle = videoTitle.toLowerCase();
    final lowerDescription = videoDescription.toLowerCase();

    // Database-related questions
    if (lowerTitle.contains('database') ||
        lowerDescription.contains('database')) {
      if (lowerQuestion.contains('schema') ||
          lowerQuestion.contains('table') ||
          lowerQuestion.contains('design')) {
        return 'Database schema design is a critical part of '
            'application development. You should carefully plan your '
            'tables, relationships, and indexes based on your data '
            'requirements. In this video, we covered normalization '
            'principles, entity-relationship diagrams, and best '
            'practices for structural design.';
      } else if (lowerQuestion.contains('query') ||
          lowerQuestion.contains('sql')) {
        return 'SQL queries are used to retrieve and manipulate data. '
            'The video discussed SELECT, INSERT, UPDATE, and DELETE '
            'operations. Remember to use WHERE clauses to filter data '
            'and JOIN clauses to combine data from multiple tables.';
      } else if (lowerQuestion.contains('performance') ||
          lowerQuestion.contains('optimization')) {
        // ignore: lines_longer_than_80_chars
        return 'Performance optimization in databases involves creating proper indexes, writing efficient queries, and monitoring query execution plans. Use EXPLAIN to understand how your queries are executed and identify bottlenecks.';
      } else if (lowerQuestion.contains('normalization')) {
        // ignore: lines_longer_than_80_chars
        return 'Normalization is the process of reducing data redundancy. There are multiple normal forms (1NF, 2NF, 3NF, BCNF). The video covered how to organize your data to minimize duplication while maintaining data integrity.';
      }
    }

    // Networking-related questions
    if (lowerTitle.contains('network') ||
        lowerDescription.contains('network')) {
      if (lowerQuestion.contains('protocol') ||
          lowerQuestion.contains('tcp') ||
          lowerQuestion.contains('ip')) {
        // ignore: lines_longer_than_80_chars
        return 'Network protocols define how devices communicate. TCP/IP is the foundation of modern internet. TCP handles reliable, connection-oriented communication while UDP is connectionless and faster. The video explained the OSI model and how these protocols work at different layers.';
      } else if (lowerQuestion.contains('routing') ||
          lowerQuestion.contains('packet')) {
        // ignore: lines_longer_than_80_chars
        return 'Routing is the process of determining paths for data packets across networks. Routers use routing tables and protocols like OSPF and BGP to determine the best path. The video discussed how packets are forwarded through the network.';
      } else if (lowerQuestion.contains('security') ||
          lowerQuestion.contains('firewall')) {
        // ignore: lines_longer_than_80_chars
        return 'Network security involves firewalls, encryption, and access controls. Firewalls filter traffic based on rules, while encryption protects data in transit. The video covered common security threats and mitigation strategies.';
      } else if (lowerQuestion.contains('bandwidth') ||
          lowerQuestion.contains('latency')) {
        // ignore: lines_longer_than_80_chars
        return 'Bandwidth refers to the maximum data transfer rate, while latency is the delay in transmission. High bandwidth with low latency provides the best performance. The video discussed how network architecture affects these metrics.';
      }
    }

    // DevOps-related questions
    if (lowerTitle.contains('devops') || lowerDescription.contains('devops')) {
      if (lowerQuestion.contains('deployment') ||
          lowerQuestion.contains('docker') ||
          lowerQuestion.contains('container')) {
        // ignore: lines_longer_than_80_chars
        return 'Containerization using Docker allows you to package applications with all dependencies. The video covered Dockerfile creation, image building, and container orchestration. Containers ensure consistency across development and production environments.';
      } else if (lowerQuestion.contains('ci/cd') ||
          lowerQuestion.contains('pipeline')) {
        // ignore: lines_longer_than_80_chars
        return 'CI/CD pipelines automate testing and deployment. Continuous Integration runs tests on every code change, while Continuous Deployment automatically deploys successful builds. The video discussed tools like Jenkins, GitLab CI, and GitHub Actions.';
      } else if (lowerQuestion.contains('kubernetes')) {
        // ignore: lines_longer_than_80_chars
        return 'Kubernetes is a container orchestration platform that manages deployment, scaling, and networking of containers. The video covered pods, services, deployments, and how Kubernetes maintains desired state automatically.';
      } else if (lowerQuestion.contains('monitoring') ||
          lowerQuestion.contains('logging')) {
        // ignore: lines_longer_than_80_chars
        return 'Monitoring and logging are critical for DevOps. Collecting metrics on CPU, memory, and application performance helps identify issues. Log aggregation tools centralize logs from all services for easier debugging.';
      }
    }

    // Security-related questions
    if (lowerTitle.contains('security') ||
        lowerDescription.contains('security')) {
      if (lowerQuestion.contains('encryption') ||
          lowerQuestion.contains('cipher')) {
        // ignore: lines_longer_than_80_chars
        return 'Encryption protects data using mathematical algorithms. Symmetric encryption uses one key for both encryption and decryption, while asymmetric encryption uses public/private key pairs. The video explained AES, RSA, and their applications.';
      } else if (lowerQuestion.contains('authentication') ||
          lowerQuestion.contains('password')) {
        // ignore: lines_longer_than_80_chars
        return 'Authentication verifies user identity. Strong passwords, multi-factor authentication (2FA), and biometric authentication are common approaches. Never store plain passwords; always use hashing with salt.';
      } else if (lowerQuestion.contains('vulnerability') ||
          lowerQuestion.contains('attack')) {
        // ignore: lines_longer_than_80_chars
        return 'Common vulnerabilities include SQL injection, XSS (Cross-Site Scripting), CSRF, and buffer overflow. The video discussed prevention techniques and security best practices to protect against these attacks.';
      } else if (lowerQuestion.contains('ssl') ||
          lowerQuestion.contains('tls')) {
        // ignore: lines_longer_than_80_chars
        return 'SSL/TLS protocols provide secure communication over networks. They establish encrypted connections between clients and servers using certificates. The video covered how HTTPS works and certificate validation.';
      }
    }

    // JavaScript/Web development questions
    if ((lowerTitle.contains('javascript') ||
            lowerTitle.contains('web') ||
            lowerDescription.contains('javascript') ||
            lowerDescription.contains('web')) &&
        !lowerTitle.contains('network')) {
      if (lowerQuestion.contains('async') ||
          lowerQuestion.contains('await') ||
          lowerQuestion.contains('promise')) {
        // ignore: lines_longer_than_80_chars
        return 'Asynchronous programming in JavaScript handles operations that take time (API calls, file I/O). Promises and async/await provide cleaner ways to handle async code. The video explained how the event loop works and how to avoid callback hell.';
      } else if (lowerQuestion.contains('dom') ||
          lowerQuestion.contains('event')) {
        // ignore: lines_longer_than_80_chars
        return 'The DOM (Document Object Model) represents the HTML structure as a tree. Event handling allows you to respond to user interactions. The video covered event listeners, event delegation, and best practices for DOM manipulation.';
      } else if (lowerQuestion.contains('react') ||
          lowerQuestion.contains('component')) {
        // ignore: lines_longer_than_80_chars
        return 'React uses component-based architecture for building UIs. Components can be functional or class-based. The video covered props, state, hooks, and how React\'s virtual DOM improves performance.';
      }
    }

    // General educational responses
    if (lowerQuestion.contains('why') || lowerQuestion.contains('explain')) {
      // ignore: lines_longer_than_80_chars
      return 'Great question! This is an important concept covered in the video. The key takeaway is to understand the fundamentals and practice applying them. Make sure to watch the specific section of the video where this topic is covered, and try working through the examples.';
    }

    if (lowerQuestion.contains('how')) {
      // ignore: lines_longer_than_80_chars
      return 'The video demonstrates the step-by-step process of how this works. I recommend reviewing that section carefully. Practice implementing it yourself to better understand the mechanics. Feel free to ask if you need clarification on any specific step.';
    }

    if (lowerQuestion.contains('example')) {
      // ignore: lines_longer_than_80_chars
      return 'The video includes practical examples demonstrating this concept. Review the example section to see how the theory applies in real-world scenarios. Try modifying the example to understand how different parameters affect the outcome.';
    }

    // Default helpful response
    // ignore: lines_longer_than_80_chars
    return 'That\'s a great question about the video content! Based on the topics covered in "$videoTitle", this relates to the core concepts discussed. I encourage you to review the relevant section of the video, try the examples, and practice the concepts. If you need more clarification, feel free to ask another question!';
  }

  // Generate follow-up suggestions based on conversation
  static List<String> getSuggestedQuestions(String videoTitle) {
    final suggestions = <String>[];

    if (videoTitle.toLowerCase().contains('database')) {
      suggestions.addAll([
        'What is database normalization?',
        'How do I optimize database queries?',
        'What are the differences between SQL and NoSQL?',
        'How do indexes improve performance?',
      ]);
    } else if (videoTitle.toLowerCase().contains('network')) {
      suggestions.addAll([
        'How do routing protocols work?',
        'What is the difference between TCP and UDP?',
        'How does DNS work?',
        'What are the OSI layers?',
      ]);
    } else if (videoTitle.toLowerCase().contains('devops')) {
      suggestions.addAll([
        'What is containerization?',
        'How do CI/CD pipelines work?',
        'What is Kubernetes?',
        'How do I set up monitoring?',
      ]);
    } else if (videoTitle.toLowerCase().contains('security')) {
      suggestions.addAll([
        'How does encryption work?',
        'What are common security vulnerabilities?',
        'How do authentication systems work?',
        'What is two-factor authentication?',
      ]);
    } else {
      suggestions.addAll([
        'Can you explain this concept?',
        'How is this used in practice?',
        'What are some common mistakes?',
        'How do I implement this?',
      ]);
    }

    return suggestions;
  }
}
