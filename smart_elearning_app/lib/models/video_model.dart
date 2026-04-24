class Video {
  Video({
    required this.id,
    required this.title,
    required this.videoUrl,
    required this.durationMinutes,
    required this.description,
    required this.thumbnailUrl,
    required this.instructor,
    required this.viewCount,
    required this.uploadDate,
    this.mp4Url, // Optional: Direct MP4 file for restricted videos
  });

  /// Parse Video from JSON
  factory Video.fromJson(Map<String, dynamic> json) => Video(
        id: json['id']?.toString() ?? '',
        title: json['title'] ?? '',
        videoUrl: json['videoUrl'] ?? '',
        durationMinutes: json['durationMinutes'] ?? 0,
        description: json['description'] ?? '',
        thumbnailUrl: json['thumbnailUrl'] ?? '',
        instructor: json['instructor'] ?? '',
        viewCount: json['viewCount'] ?? 0,
        uploadDate: json['uploadDate'] != null
            ? DateTime.parse(json['uploadDate'].toString())
            : DateTime.now(),
        mp4Url: json['mp4Url'], // Firebase Storage URL for MP4
      );

  final String id;
  final String title;
  final String videoUrl;
  final int durationMinutes;
  final String description;
  final String thumbnailUrl;
  final String instructor;
  final int viewCount;
  final DateTime uploadDate;
  final String? mp4Url; // Optional: Direct MP4 video URL (Firebase Storage)

  /// Convert to JSON for API requests
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'videoUrl': videoUrl,
        'durationMinutes': durationMinutes,
        'description': description,
        'thumbnailUrl': thumbnailUrl,
        'instructor': instructor,
        'viewCount': viewCount,
        'uploadDate': uploadDate.toIso8601String(),
        if (mp4Url != null) 'mp4Url': mp4Url,
      };
}
