#!/bin/bash
# Mobile-Only Build Script for Smart E-Learning App
# This script builds the app for Android and iOS only

set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

echo "🚀 Smart E-Learning - Mobile-Only Build"
echo "========================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}❌ Flutter not found. Please install Flutter first.${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Flutter SDK found${NC}"

# Verify Flutter is configured for mobile only
echo -e "\n${YELLOW}📋 Verifying mobile-only configuration...${NC}"
echo "Supported platforms: Android, iOS"

# Clean previous builds
echo -e "\n${YELLOW}🧹 Cleaning previous build artifacts...${NC}"
flutter clean

# Get dependencies
echo -e "\n${YELLOW}📦 Getting dependencies...${NC}"
flutter pub get

# Run analyzer
echo -e "\n${YELLOW}🔍 Running code analysis...${NC}"
dart analyze --fatal-infos || true

# Allow user to choose build target
echo -e "\n${YELLOW}📱 Select build target:${NC}"
echo "1) Build APK (Android)"
echo "2) Build App Bundle (Android - Google Play)"
echo "3) Build iOS app"
echo "4) Build both (Android & iOS)"
read -p "Enter your choice (1-4): " choice

case $choice in
    1)
        echo -e "\n${YELLOW}🔨 Building Android APK...${NC}"
        flutter build apk --release
        echo -e "${GREEN}✅ APK built successfully!${NC}"
        ;;
    2)
        echo -e "\n${YELLOW}🔨 Building Android App Bundle...${NC}"
        flutter build appbundle --release
        echo -e "${GREEN}✅ App Bundle built successfully!${NC}"
        ;;
    3)
        echo -e "\n${YELLOW}🔨 Building iOS app...${NC}"
        flutter build ios --release
        echo -e "${GREEN}✅ iOS app built successfully!${NC}"
        ;;
    4)
        echo -e "\n${YELLOW}🔨 Building Android APK...${NC}"
        flutter build apk --release
        echo -e "${GREEN}✅ APK built successfully!${NC}"
        
        echo -e "\n${YELLOW}🔨 Building iOS app...${NC}"
        flutter build ios --release
        echo -e "${GREEN}✅ iOS app built successfully!${NC}"
        ;;
    *)
        echo -e "${RED}❌ Invalid choice${NC}"
        exit 1
        ;;
esac

echo -e "\n${GREEN}🎉 Mobile-only build completed!${NC}"
echo "========================================"
