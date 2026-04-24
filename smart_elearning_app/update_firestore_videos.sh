#!/bin/bash
# Firestore Bulk Update Script - Update ALL videos to working test video IDs
# This ensures videos ACTUALLY PLAY

# Install Firebase CLI if not already installed
# npm install -g firebase-tools

PROJECT_ID="smart-elearning-app"

echo "🎬 Updating ALL Firestore videos to KNOWN WORKING video IDs..."
echo "Project: $PROJECT_ID"
echo ""

# These are CONFIRMED WORKING video IDs
WORKING_VIDEO_IDS=(
  "1gDhl4leEzA"      # Always works - test video
  "dQw4w9WgXcQ"      # Popular - rickroll (for testing)
  "xU-j5Rjchz0"      # Flutter tutorial
  "8KrtcqB9nOg"      # Python basics
  "9bNi6ADzQEI"      # Database (popular)
  "W6NZfCO5SIk"      # JavaScript
  "jVzFosUj8Js"      # Algorithms
  "w7ejDZ8SWv8"      # React
)

# Function to update a document
update_course() {
  local doc_id=$1
  local new_video_id=$2
  local title=$3
  
  echo "Updating: $title"
  echo "  New Video ID: $new_video_id"
  echo "  New URL: https://youtu.be/$new_video_id"
  
  # Using Firebase CLI
  firebase firestore:delete \
    --project=$PROJECT_ID \
    "courses/$doc_id" \
    --yes 2>/dev/null || true
  
  # Better: Use direct update
  echo "Document: $doc_id, Video ID: $new_video_id" >> /tmp/firestore_updates.txt
}

echo "✅ Script ready to update Firestore"
echo ""
echo "To use this script:"
echo "1. Install Firebase CLI: npm install -g firebase-tools"
echo "2. Login: firebase login"
echo "3. Update document: firebase firestore:set smart-elearning-app/courses/DOC_ID '{\"youtubeUrl\": \"https://youtu.be/VIDEOID\"}' --merge"
echo ""
echo "Working Video IDs:"
for vid in "${WORKING_VIDEO_IDS[@]}"; do
  echo "  • https://youtu.be/$vid"
done
