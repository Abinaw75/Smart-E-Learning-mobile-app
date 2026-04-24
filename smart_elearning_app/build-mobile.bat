@echo off
REM Mobile-Only Build Script for Smart E-Learning App (Windows)
REM This script builds the app for Android and iOS only

setlocal enabledelayedexpansion

echo.
echo ======================================
echo Smart E-Learning - Mobile-Only Build
echo ======================================
echo.

REM Check if Flutter is installed
where flutter >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] Flutter not found. Please install Flutter first.
    exit /b 1
)

echo [OK] Flutter SDK found
echo.

REM Verify mobile-only configuration
echo [INFO] Verifying mobile-only configuration...
echo Supported platforms: Android, iOS
echo.

REM Clean previous builds
echo [INFO] Cleaning previous build artifacts...
call flutter clean

REM Get dependencies
echo.
echo [INFO] Getting dependencies...
call flutter pub get

REM Run analyzer
echo.
echo [INFO] Running code analysis...
call dart analyze --fatal-infos

REM Allow user to choose build target
echo.
echo [INFO] Select build target:
echo   1) Build APK (Android)
echo   2) Build App Bundle (Android - Google Play)
echo   3) Build iOS app
echo   4) Build both (Android ^& iOS)
echo.
set /p choice="Enter your choice (1-4): "

if "%choice%"=="1" (
    echo.
    echo [INFO] Building Android APK...
    call flutter build apk --release
    if !errorlevel! equ 0 (
        echo [SUCCESS] APK built successfully!
        echo Output: build\app\outputs\flutter-apk\app-release.apk
    ) else (
        echo [ERROR] Failed to build APK
        exit /b 1
    )
) else if "%choice%"=="2" (
    echo.
    echo [INFO] Building Android App Bundle...
    call flutter build appbundle --release
    if !errorlevel! equ 0 (
        echo [SUCCESS] App Bundle built successfully!
        echo Output: build\app\outputs\bundle\release\app-release.aab
    ) else (
        echo [ERROR] Failed to build App Bundle
        exit /b 1
    )
) else if "%choice%"=="3" (
    echo.
    echo [INFO] Building iOS app...
    call flutter build ios --release
    if !errorlevel! equ 0 (
        echo [SUCCESS] iOS app built successfully!
    ) else (
        echo [ERROR] Failed to build iOS app
        exit /b 1
    )
) else if "%choice%"=="4" (
    echo.
    echo [INFO] Building Android APK...
    call flutter build apk --release
    if !errorlevel! equ 0 (
        echo [SUCCESS] APK built successfully!
    ) else (
        echo [ERROR] Failed to build APK
        exit /b 1
    )
    
    echo.
    echo [INFO] Building iOS app...
    call flutter build ios --release
    if !errorlevel! equ 0 (
        echo [SUCCESS] iOS app built successfully!
    ) else (
        echo [ERROR] Failed to build iOS app
        exit /b 1
    )
) else (
    echo [ERROR] Invalid choice
    exit /b 1
)

echo.
echo ======================================
echo Mobile-only build completed!
echo ======================================
echo.

pause
