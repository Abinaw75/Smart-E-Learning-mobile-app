# YouTube Player Integration Guide

## Overview
This guide explains how to use the YouTube player components in the Smart E-Learning app. The implementation uses the `youtube_player_flutter` package for native Flutter YouTube playback.

## Components

### 1. **YoutubeVideoPlayerScreen** (Full Screen Player)
Location: `lib/screens/student/youtube_video_player_screen.dart`

A dedicated screen for fullscreen video playback with complete controls and information.

**Features:**
- Fullscreen video playback
- Auto-play
- Progress bar
- Caption support
- Proper error handling
- Video title and description

**Usage:**
```dart
import 'package:smart_elearning_app/screens/student/youtube_video_player_screen.dart';

// Navigate to player screen
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => YoutubeVideoPlayerScreen(
      videoUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
      videoTitle: 'How to Learn Flutter',
    ),
  ),
);
```

**Constructor Parameters:**
- `videoUrl` (String, required): Full YouTube URL or video ID
  - Examples:
    - `https://www.youtube.com/watch?v=dQw4w9WgXcQ`
    - `https://youtu.be/dQw4w9WgXcQ`
    - `dQw4w9WgXcQ`
- `videoTitle` (String, required): Title to display in AppBar

---

### 2. **EmbeddedYoutubePlayer** (Widget for Embedding)
Location: `lib/widgets/embedded_youtube_player.dart`

A reusable widget that can be embedded in any screen (video lists, course details, etc.)

**Features:**
- Compact player without fullscreen AppBar
- Progress indicator
- Play/pause controls
- Callbacks for ready/ended events
- Auto-play option
- Customizable height

**Usage:**
```dart
import 'package:smart_elearning_app/widgets/embedded_youtube_player.dart';

// Embed in a list item or card
EmbeddedYoutubePlayer(
  videoUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
  height: 200,
  autoPlay: false,
  onReady: () {
    print('Video is ready to play');
  },
  onEnded: (metadata) {
    print('Video ended: ${metadata.videoId}');
    // Track progress to 100%
  },
)
```

**Constructor Parameters:**
- `videoUrl` (String, required): Full YouTube URL or video ID
- `height` (double, default: 250): Height of player
- `autoPlay` (bool, default: false): Auto-play on load
- `onReady` (VoidCallback?): Called when player is ready
- `onEnded` (Function?): Called when video ends

---

## Supported URL Formats

The player automatically extracts the video ID from any of these formats:

```
✅ https://www.youtube.com/watch?v=dQw4w9WgXcQ
✅ https://youtu.be/dQw4w9WgXcQ
✅ https://www.youtube.com/embed/dQw4w9WgXcQ
✅ dQw4w9WgXcQ (just the video ID)
```

---

## Integration Examples

### Example 1: Video List Screen
```dart
import 'package:flutter/material.dart';
import 'package:smart_elearning_app/widgets/embedded_youtube_player.dart';

class VideoListScreen extends StatelessWidget {
  final List<String> videos = [
    'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
    'https://www.youtube.com/watch?v=jNQXAC9IVRw',
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: videos.length,
      itemBuilder: (context, index) {
        return Card(
          child: EmbeddedYoutubePlayer(
            videoUrl: videos[index],
            height: 180,
            onEnded: (metadata) {
              _markVideoWatched(metadata.videoId);
            },
          ),
        );
      },
    );
  }
}
```

### Example 2: Course Details with Fullscreen Option
```dart
import 'package:flutter/material.dart';
import 'package:smart_elearning_app/widgets/embedded_youtube_player.dart';
import 'package:smart_elearning_app/screens/student/youtube_video_player_screen.dart';

class CourseDetailScreen extends StatelessWidget {
  final String videoUrl = 'https://www.youtube.com/watch?v=dQw4w9WgXcQ';
  final String courseTitle = 'Flutter Basics';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Mini player
          GestureDetector(
            onTap: () {
              // Navigate to fullscreen player
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => YoutubeVideoPlayerScreen(
                    videoUrl: videoUrl,
                    videoTitle: courseTitle,
                  ),
                ),
              );
            },
            child: Stack(
              children: [
                EmbeddedYoutubePlayer(
                  videoUrl: videoUrl,
                  height: 200,
                  autoPlay: false,
                ),
                Center(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    padding: EdgeInsets.all(12),
                    child: Icon(
                      Icons.fullscreen,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Course details...
        ],
      ),
    );
  }
}
```

---

## Error Handling

Both components handle errors gracefully:

1. **Invalid URL**: Shows error message and retry button
2. **Network Issues**: Retries automatically
3. **Playback Failed**: Shows error state with clear messaging

### Example: Handling Errors
```dart
// In YoutubeVideoPlayerScreen, errors are auto-handled
// If video fails to load, the user sees:
// - "Video Cannot Be Loaded" error
// - Error message explaining what went wrong
// - "Try Again" button to retry
// - "Go Back" button to return to previous screen

// In EmbeddedYoutubePlayer, errors show:
// - Error icon
// - Compact error message
// - Player can be retried by rebuilding the widget
```

---

## Key Features

### ✅ **In-App Playback Only**
- No external YouTube app redirect
- No url_launcher usage
- Pure Flutter YouTube playback

### ✅ **Complete Controls**
- Play/Pause
- Fullscreen (in YoutubeVideoPlayerScreen)
- Progress bar with drag seek
- Volume control
- Captions/Subtitles

### ✅ **Performance**
- Efficient controller management
- Proper disposal to prevent memory leaks
- Auto-pause when screen deactivates

### ✅ **User Experience**
- Loading indicators
- Clear error messages
- Responsive layout
- Clean Material Design UI

---

## Troubleshooting

### Video won't play
1. Check if the YouTube URL is valid
2. Verify internet connection
3. Ensure video is embeddable (not restricted by creator)
4. Try the "Try Again" button

### Fullscreen not working
- Fullscreen is only available in `YoutubeVideoPlayerScreen`
- For embedded players, they auto-adjust to container size

### Audio not playing
- Check device volume
- Verify UNMUTE flag in YoutubePlayerController
- Check microphone/speaker settings

---

## Dependencies

Ensure `pubspec.yaml` has:
```yaml
dependencies:
  youtube_player_flutter: ^9.0.0
  flutter:
    sdk: flutter
```

Run: `flutter pub get`

---

## Migration from Previous Implementation

If migrating from WebView-based YouTube embedding:

1. Replace `WebViewWidget` with `YoutubePlayer`
2. Use `YoutubePlayerController` instead of `WebViewController`
3. Extract video IDs using `YoutubePlayer.convertUrlToId()`
4. Remove HTML/CSS building code
5. Use new error handling patterns

---

## Best Practices

1. **Always provide valid YouTube URLs**
   ```dart
   // ✅ Good
   YoutubeVideoPlayerScreen(
     videoUrl: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
     videoTitle: 'Course Title',
   )
   
   // ❌ Avoid
   YoutubeVideoPlayerScreen(
     videoUrl: 'https://example.com/video',
     videoTitle: 'Course Title',
   )
   ```

2. **Set appropriate heights for embedded players**
   ```dart
   // ✅ Good (maintains 16:9 aspect ratio)
   EmbeddedYoutubePlayer(
     videoUrl: url,
     height: 200, // width: 355 → 16:9 ratio
   )
   ```

3. **Handle video completion**
   ```dart
   EmbeddedYoutubePlayer(
     videoUrl: url,
     onEnded: (metadata) {
       // Mark video as watched
       updateUserProgress(metadata.videoId);
     },
   )
   ```

4. **Use autoPlay wisely**
   ```dart
   // Only use autoPlay=true for dedicated video screens
   YoutubeVideoPlayerScreen(
     videoUrl: url,
     videoTitle: title,
   ) // autoPlay is hardcoded to true

   // Keep autoPlay=false for embedded players
   EmbeddedYoutubePlayer(
     videoUrl: url,
     autoPlay: false, // User explicitly starts video
   )
   ```

---

## Support

For issues or features:
1. Check error messages in console
2. Verify YouTube URL validity
3. Test with known working YouTube URLs
4. Check internet connectivity
5. Ensure youtube_player_flutter package is installed
