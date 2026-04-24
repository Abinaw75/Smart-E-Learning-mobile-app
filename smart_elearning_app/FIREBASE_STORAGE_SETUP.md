# Firebase Storage Setup Guide

## 🔥 CRITICAL: Fix "Storage Path Error" - Object Not Found

If you see: **"❌ File not found at storage path"** or **"object-not-found"** error

### The Root Cause
Firebase Storage rules are either:
- ❌ Missing/not configured
- ❌ Denying write access
- ❌ Too restrictive

### ✅ QUICK FIX (Follow These Steps)

1. **Open Firebase Console**
   - Go to: https://console.firebase.google.com/
   - Select your project

2. **Navigate to Storage**
   - Click on **"Storage"** in left sidebar
   - Click on **"Rules"** tab (top of page)

3. **Replace ALL rules** with this code:

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // ✅ Main rule: Allow ALL authenticated users to read/write everywhere
    match /{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
      allow delete: if request.auth != null;
    }
  }
}
```

4. **Click "Publish"** (blue button, top right)
   - Wait for it to say "✅ Published"

5. **Wait 30 seconds** for rules to propagate

6. **Try uploading again** in the app

---

## Expected Result After Fix

✅ Upload should say: **"✓ Material uploaded successfully!"**

If still failing → Check troubleshooting below

---

## 📊 Better Rules (More Secure)

If you want more specific rules later:

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Allow study-materials uploads
    match /study-materials/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
      allow delete: if request.auth != null;
    }
    
    // Deny everything else
    match /{allPaths=**} {
      allow read: if false;
      allow write: if false;
    }
  }
}
```

---

## 🐛 Troubleshooting

### Error: "Permission Denied"
```
Firebase Storage rules deny access
↓
FIX: Replace rules with code above
Then click Publish
```

### Error: "Object Not Found"
```
File path doesn't exist in Storage OR rules don't allow write
↓
FIX: Ensure rules are published and say ✅
Try uploading a very small file (.txt) first
```

### Error: "Unauthenticated"
```
User is not logged in
↓
FIX: Make sure you're logged in as Staff member
Check email/password are correct
```

### Error: "Network/Retry Limit"
```
Internet connection issue OR file too large
↓
FIX: Check WiFi/mobile data
Try with smaller file (< 5MB)
Try again in 30 seconds
```

---

## 📋 Verify Your Setup

After publishing rules, verify:

1. **Rules show ✅ Published**
   - Firebase Console → Storage → Rules
   - Should show green checkmark

2. **Browse Storage Files**
   - Firebase Console → Storage → Files
   - Should be empty (no existing files yet)
   - Try uploading a test file

3. **User is Logged In**
   - Check app shows your email at top
   - Must be logged in as "Staff" role

---

## 🚀 Step-by-Step Upload Test

1. **Open the app** on device/emulator
2. **Login as Staff** (email/password)
3. **Go to:** Staff Dashboard → Upload Study Material
4. **Fill the form:**
   - Title: `Test Upload`
   - Description: `Testing upload functionality`
   - Department: Select **CSE** (or any option)
   - File: Choose a **small PDF** (< 1MB)
5. **Click "Upload Material"**
6. **Watch the console** for these messages in order:
   ```
   📤 Starting upload...
   📄 Original file: ...
   📍 Storage path: study-materials/CSE/...
   🔄 Creating upload task...
   📊 Progress: 0%
   📊 Progress: 50%
   📊 Progress: 100%
   ✅ Upload successful!
   🔗 Download URL: https://...
   💾 Saving to Firestore...
   ✅ Firestore save complete!
   ```

7. **Success Message**: "✓ Material uploaded successfully!"

---

## 📁 File Structure in Storage

After successful uploads, files appear at:

```
gs://your-bucket-name/study-materials/
  ├── CSE/
  │   ├── Abinaw.pdf
  │   └── lecture1.docx
  ├── IT/
  │   ├── python.pdf
  │   └── networking.pptx
  └── AIDS/
      └── ai_notes.pdf
```

---

## 🔍 Debug: Check Logs

### In VS Code Terminal:
```bash
flutter logs
```

### Look for these patterns:
- ✅ means success
- ⚠️ or ❌ means warning/error
- 📤 📍 📊 ✅ 🔗 💾 are upload progress markers

### Common Debug Output:
```
I/flutter: 📤 Starting upload...
I/flutter: 📍 Storage path: study-materials/CSE/Abinaw.pdf
I/flutter: 📊 Progress: 50%
I/flutter: ✅ Upload successful!
```

---

## 💡 Quick Reference

| What | Where |
|------|-------|
| **Firebase Console** | https://console.firebase.google.com/ |
| **Storage Rules** | Firebase → Storage → Rules tab |
| **Published Status** | Check for ✅ green indicator |
| **Test Upload** | App → Staff Dashboard → Upload Material |
| **Debug Logs** | `flutter logs` or VS Code Debug Console |
| **Help** | Check messages in app (red snackbar) |

---

## ⚠️ Common Mistakes

❌ **Wrong**: Copying rules without publishing
✅ **Right**: Replace → Publish → Wait 30 seconds

❌ **Wrong**: Uploading before logging in
✅ **Right**: Login first → Check email shown → Then upload

❌ **Wrong**: Using old rule syntax
✅ **Right**: Use `rules_version = '2';` (at top)

❌ **Wrong**: Uploading huge files
✅ **Right**: Test with small file first (< 1MB)

---

## 🎯 Still Not Working?

1. **Verify rules are published** - Green checkmark visible?
2. **Hard refresh** - Close app completely, reopen
3. **Clear cache** - Settings → Apps → Smart E-Learning → Storage → Clear Cache
4. **Try different file** - Test with a different .pdf or .docx
5. **Check network** - Make sure WiFi/cellular is working
6. **Restart device** - Power off/on the phone/emulator

If still stuck → Check debug logs with `flutter logs`

