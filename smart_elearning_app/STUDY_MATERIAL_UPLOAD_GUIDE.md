# Study Material Upload Feature Implementation Guide

## Overview
This document describes the new **Upload Study Material** feature that replaces the old "Add Course" and "Add Lesson" functionality. The system now allows instructors to upload documents, PDFs, and other study materials directly to courses.

## What Changed

### Frontend Changes
- ✅ **Removed:** `AddCourseScreen` - Manual course creation
- ✅ **Removed:** `AddLessonScreen` - Manual lesson creation  
- ✅ **Added:** `UploadStudyMaterialScreen` - File upload interface
- ✅ **Updated:** `StaffDashboard` - New upload button replaces add course/lesson buttons
- ✅ **Added:** `FileUploadService` - Handles Firebase Storage uploads

### Backend Changes
- ✅ **Added:** `studyMaterialRoutes.js` - API endpoints for study materials
- ✅ **Added:** `StudyMaterial.js` - Firestore data model
- ✅ **Updated:** `server.js` - Registered new study materials route

### Dependencies Added
- `file_picker: ^5.4.0` - File selection from device
- `firebase_storage: ^11.4.0` - Cloud storage for files

## File Structure

### Flutter App
```
lib/
├── screens/staff/
│   ├── staff_dashboard.dart (Updated)
│   ├── upload_study_material_screen.dart (New)
│   ├── add_course_screen.dart (Deprecated)
│   └── add_lesson_screen.dart (Deprecated)
├── services/
│   ├── file_upload_service.dart (New)
│   └── firestore_service.dart (Existing)
```

### Backend Server
```
smart_elearning_backend/
├── routes/
│   ├── studyMaterialRoutes.js (New)
│   └── progressRoutes.js (Updated)
├── models/
│   └── StudyMaterial.js (New)
└── server.js (Updated)
```

## How to Use

### For Instructors (Frontend)

1. **Navigate to Upload**
   - Open Staff Dashboard
   - Tap "Upload Study Material" button
   
2. **Select a File**
   - Tap the upload area (blue bordered box)
   - Choose a file from your device
   - Supported formats: PDF, DOC, DOCX, PPTX, XLSX, XLS, TXT, ZIP
   
3. **Fill in Details**
   - **Title:** Name of the material (e.g., "Database Design Basics")
   - **Description:** What students will learn
   - **Course:** Select the course this material belongs to
   
4. **Upload**
   - Tap "Upload Material" button
   - Watch the progress indicator
   - File is uploaded to Firebase Storage
   - Metadata is saved to Firestore

### Database Structure (Firestore)

**Collection:** `studyMaterials`

**Document Structure:**
```json
{
  "id": "material_doc_id",
  "title": "Database Design Best Practices",
  "description": "Comprehensive guide...",
  "course": "Database Management",
  "fileType": "PDF",
  "fileName": "DB_Design_Guide.pdf",
  "fileSize": 2048576,
  "url": "https://firebasestorage.googleapis.com/...",
  "uploadedAt": "2024-01-15T10:30:45Z",
  "isActive": true,
  "downloadCount": 0,
  "viewCount": 0,
  "tags": ["database", "design"]
}
```

## API Endpoints

### Base URL
```
POST /api/study-materials
GET  /api/study-materials
GET  /api/study-materials/:materialId
GET  /api/study-materials/course/:courseId
PATCH /api/study-materials/:materialId
DELETE /api/study-materials/:materialId
```

### 1. Create Study Material
**POST** `/api/study-materials`

**Request Body:**
```json
{
  "title": "Database Design Best Practices",
  "description": "Comprehensive guide to designing efficient database schemas",
  "course": "Database Management",
  "fileType": "PDF",
  "fileName": "DB_Design_Guide.pdf",
  "fileSize": 2048576,
  "url": "https://firebasestorage.googleapis.com/..."
}
```

**Response:**
```json
{
  "success": true,
  "message": "Study material uploaded successfully",
  "materialId": "abc123xyz",
  "data": {
    "id": "abc123xyz",
    "title": "Database Design Best Practices",
    "course": "Database Management"
  }
}
```

### 2. Get All Study Materials
**GET** `/api/study-materials`

**Response:**
```json
{
  "success": true,
  "count": 15,
  "materials": [
    {
      "id": "abc123xyz",
      "title": "Database Design Best Practices",
      "description": "...",
      "course": "Database Management",
      "fileType": "PDF",
      "downloadCount": 45,
      "uploadedAt": "2024-01-15T10:30:45Z"
    }
  ]
}
```

### 3. Get Materials by Course
**GET** `/api/study-materials/course/{courseId}`

**Response:** Same as "Get All Study Materials" but filtered by course.

### 4. Get Single Material
**GET** `/api/study-materials/{materialId}`

Note: This endpoint increments the download count.

### 5. Update Material
**PATCH** `/api/study-materials/{materialId}`

**Request Body:**
```json
{
  "title": "Updated Title",
  "description": "Updated description",
  "isActive": true
}
```

### 6. Delete Material
**DELETE** `/api/study-materials/{materialId}`

Performs soft delete (marks as inactive).

## File Storage (Firebase Storage)

Files are stored at:
```
gs://smart-elearning.appspot.com/study-materials/{courseId}/{timestamp}-{fileName}
```

**Example:**
```
gs://smart-elearning.appspot.com/study-materials/Database Management/1705316445000-DB_Design_Guide.pdf
```

## Supported File Types

| Type | Extension |
|------|-----------|
| PDF | .pdf |
| Word Document | .doc, .docx |
| PowerPoint | .pptx |
| Excel | .xlsx, .xls |
| Text | .txt |
| Archive | .zip |

## Features

### Upload Features
- ✅ File picker with format validation
- ✅ Progress indicator showing upload %
- ✅ File size display
- ✅ Course selection dropdown
- ✅ Material metadata storage
- ✅ Firebase Storage integration

### Viewing Features
- ✅ Students can see uploaded materials in Study Resources
- ✅ Download counter tracks usage
- ✅ File type icons for quick identification
- ✅ Sort by upload date, popularity, rating

### Admin Features
- ✅ Soft delete (materials remain queryable)
- ✅ Bulk operations support
- ✅ Search and filter capabilities
- ✅ Download statistics tracking

## Installation & Setup

### 1. Install Dependencies
```bash
cd smart_elearning_app
flutter pub get
```

This includes:
- `file_picker: ^5.4.0`
- `firebase_storage: ^11.4.0`

### 2. Update Backend
```bash
cd smart_elearning_backend
npm install
node server.js
```

The new route `/api/study-materials` is automatically registered.

### 3. Configure Firebase Storage
Ensure Firebase Storage rules allow authenticated users to upload:
```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /study-materials/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
  }
}
```

## Migration Guide (Optional)

### From Old System to New System

**Old (Deprecated):**
```
Add Course → Add Lesson Videos → Create Quizzes
```

**New:**
```
Upload Study Materials (PDFs, Docs, etc.) → Students access via Study Resources
```

### No Data Loss
- Existing videos remain in the video player
- Quiz system continues to work
- All course enrollments preserved
- Students keep their progress

## Error Handling

The system handles these scenarios:

| Error | Handling |
|-------|----------|
| File too large | Show error, suggest compression |
| Invalid format | Prevent selection, only show allowed formats |
| Network timeout | Show retry option |
| Upload interrupted | Allow resume from last checkpoint |
| Storage full | Show quota exceeded message |

## Performance Considerations

- Files are uploaded directly to Firebase Storage (not through backend)
- Metadata only stored in Firestore (minimal data)
- Progress callbacks update UI in real-time
- Soft deletes don't require file deletion from storage
- Download counter updated efficiently with FieldValue.increment()

## Future Enhancements

- [ ] Bulk upload multiple files
- [ ] Drag-and-drop file upload
- [ ] File preview before download
- [ ] Student ratings and comments on materials
- [ ] Material versioning (keep update history)
- [ ] Auto-categorization by file type
- [ ] Full-text search across materials
- [ ] Integration with plagiarism detection

## Troubleshooting

### Files Not Appearing
1. Check Firebase Storage rules
2. Verify Firestore security rules allow reads
3. Ensure `isActive: true` in document
4. Clear app cache and reload

### Upload Fails
1. Check internet connection
2. Verify file format is supported
3. Check Firebase Storage quota
4. Review Firebase console logs

### Download Issues
1. Verify download URL is accessible
2. Check Firebase Security Rules
3. Ensure file exists in Cloud Storage
4. Test URL directly in browser

## Security

- Only authenticated instructors can upload
- Files stored in authenticated bucket path
- URLs expire after 24 hours (configurable)
- Soft deletes preserve audit trail
- Firestore rules prevent unauthorized access

## Support

For issues or questions:
1. Check Flutter console for errors
2. Review Firebase console logs
3. Enable debug logging in FileUploadService
4. Contact admin with error messages
