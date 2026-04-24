# Video URL Verification Guide

## Overview
This guide explains how to properly format and verify YouTube video URLs in the e-learning app's Firestore database.

## Valid YouTube URL Formats

The app supports **THREE** valid YouTube URL formats:

### 1. **Standard YouTube Format** (Recommended)
```
https://www.youtube.com/watch?v=VIDEO_ID
```
**Example:**
```
https://www.youtube.com/watch?v=1xipg02wu8s
```

### 2. **Shortened youtu.be Format**
```
https://youtu.be/VIDEO_ID
```
**Example:**
```
https://youtu.be/1xipg02wu8s
```

### 3. **YouTube Format with Additional Parameters**
```
https://www.youtube.com/watch?v=VIDEO_ID&t=0s&list=...
```
The app extracts just the `VIDEO_ID` and ignores additional parameters.

---

## Invalid URL Formats

❌ **DO NOT use these formats:**
- `https://youtube.com/watch?v=1xipg02wu8s` (missing `www.` - sometimes fails)
- `https://www.youtube.com/embed/1xipg02wu8s` (embed format)
- `https://www.youtube.com/0/channel/...` (channel URLs)
- Relative URLs: `/watch?v=...`
- Local files: `file:///path/to/video.mp4`

---

## How to Get a Video ID

### Method 1: From YouTube URL
If you have: `https://www.youtube.com/watch?v=**1xipg02wu8s**`
The VIDEO_ID is: `1xipg02wu8s` (11 characters, alphanumeric + underscore/hyphen)

### Method 2: From youtu.be Link
If you have: `https://youtu.be/**1xipg02wu8s**`
The VIDEO_ID is: `1xipg02wu8s`

### Method 3: Find on YouTube
1. Go to youtube.com
2. Find the video you want
3. Copy the URL from the address bar
4. Extract the VIDEO_ID (11-character code)

---

## Firestore Lesson Document Structure

When creating a lesson (video) in Firestore, use this exact structure:

```javascript
{
  "id": "lesson-unique-id",
  "sectionId": "section-001",
  "courseId": "CSE-001",
  "title": "Introduction to Flutter",
  "description": "Learn Flutter basics and framework overview",
  "videoUrl": "https://www.youtube.com/watch?v=1xipg02wu8s",  // ✅ MUST BE VALID FORMAT
  "duration": 6000,  // in seconds
  "lessonOrder": 0,
  "thumbnailUrl": "https://img.youtube.com/vi/1xipg02wu8s/default.jpg",
  "uploadedAt": "2024-01-15T10:30:00.000Z",
  "uploadedBy": "instructor-id",
  "createdAt": "2024-01-15T10:30:00.000Z"
}
```

---

## URL Extraction Logic (How the App Works)

The app uses this logic to extract video IDs from URLs:

```dart
/// Extract video ID from YouTube URL
String? _extractVideoId(String url) {
  try {
    // Try built-in method first
    final videoId = YoutubePlayerController.convertUrlToId(url);
    if (videoId != null && videoId.isNotEmpty) return videoId;

    final cleanUrl = url.trim();

    // Handle youtu.be/VIDEO_ID format
    if (cleanUrl.contains('youtu.be/')) {
      final startIndex = cleanUrl.indexOf('youtu.be/') + 'youtu.be/'.length;
      var id = cleanUrl.substring(startIndex);
      if (id.contains('?')) id = id.substring(0, id.indexOf('?'));
      id = id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
      if (id.isNotEmpty) return id;
    }

    // Handle youtube.com/watch?v=VIDEO_ID format
    if (cleanUrl.contains('watch?v=')) {
      final vIndex = cleanUrl.indexOf('v=');
      if (vIndex != -1) {
        var id = cleanUrl.substring(vIndex + 2);
        if (id.contains('&')) id = id.substring(0, id.indexOf('&'));
        id = id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
        if (id.isNotEmpty) return id;
      }
    }
  } catch (e) {
    debugPrint('Error extracting video ID: $e');
  }
  return null;
}
```

---

## Testing Video URLs

### Test Videos (Known Working)
These videos are public and guaranteed to work for testing:

| Video | URL | ID | Duration |
|-------|-----|--|----|
| Flutter 100 min | `https://www.youtube.com/watch?v=1xipg02wu8s` | `1xipg02wu8s` | ~100 min |
| Flutter Widgets | `https://youtu.be/wgTBLj7rMPM` | `wgTBLj7rMPM` | ~43 min |
| Dart Basics | `https://www.youtube.com/watch?v=5F-6n_2XWR8` | `5F-6n_2XWR8` | ~55 min |

### How to Verify a URL Works
1. Copy the URL to your browser (paste in address bar)
2. Video should play on YouTube directly
3. Extract the VIDEO_ID (11-character code)
4. Add to Firestore using either format

---

## Debugging URL Issues

### Browser Console Errors
When testing, open Developer Tools (F12) and check console for:

```
❌ Invalid video ID: https://...
```
- URL format is not recognized
- Video ID extraction failed
- Check URL format against Valid Formats section

```
✅ YouTube player initialized: VIDEO_ID
```
- URL was valid
- Video should play
- Check browser network tab if video still doesn't load

### Firestore Console Issues
Check firestore.google.com:
1. Go to **Firestore > lessons** collection
2. Verify each document has:
   - ✅ `videoUrl` field with proper format
   - ✅ Valid 11-character VIDEO_ID
   - ✅ URL starts with `https://`

### Common Problems

| Problem | Solution |
|---------|----------|
| "Invalid video ID" error | Use standard format: `https://www.youtube.com/watch?v=VIDEO_ID` |
| Video plays but no thumbnail | Verify thumbnailUrl: `https://img.youtube.com/vi/VIDEO_ID/default.jpg` |
| Video doesn't load | Check YouTube video is public (not private/unlisted) |
| URL extraction fails | Use built-in YouTube URL generator instead of manual typing |

---

## Staff Upload Instructions

When instructors upload videos to a section:

1. **Get YouTube URL:**
   - Go to youtube.com
   - Find the video
   - Copy URL from address bar
   - Must be in valid format

2. **Extract Video ID:**
   - Standard: `https://www.youtube.com/watch?v=**1xipg02wu8s**`
   - Shortened: `https://youtu.be/**1xipg02wu8s**`

3. **Add to Lesson:**
   - Paste full URL in `videoUrl` field
   - Generate thumbnail: `https://img.youtube.com/vi/VIDEO_ID/default.jpg`
   - Set duration (in seconds)

4. **Test:**
   - Navigate to course → section → lesson
   - Click lesson to open VideoPlayerScreen
   - Video should play immediately

---

## Code Implementation Details

### Files Involved
- `lib/widgets/youtube_video_player.dart` - Video player widget with URL extraction
- `lib/screens/student/video_player_screen.dart` - Screen that plays videos
- `lib/screens/student/course_detail_screen.dart` - Shows lessons from Firestore
- `lib/models/section_model.dart` - Lesson model with videoUrl field
- `lib/services/firestore_service.dart` - Fetches lessons from database

### Firebase Collections
```
/lessons
  ├─ /lesson-001
  │  └─ videoUrl: "https://www.youtube.com/watch?v=1xipg02wu8s"
  ├─ /lesson-002
  │  └─ videoUrl: "https://youtu.be/wgTBLj7rMPM"
```

---

## Summary Checklist

Before going live with video content:

- ✅ All video URLs follow valid formats
- ✅ All URLs tested directly on YouTube (should play)
- ✅ All VIDEO_IDs are 11 characters alphanumeric
- ✅ All Firestore documents have `videoUrl` field
- ✅ Thumbnail URLs are correct: `https://img.youtube.com/vi/VIDEO_ID/default.jpg`
- ✅ No `http://` (must be `https://`)
- ✅ No YouTube Shorts (they use different format)
- ✅ No playlist URLs (use individual video IDs)

