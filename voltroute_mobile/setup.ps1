#!/usr/bin/env pwsh
# VoltRoute Mobile — One-Click Setup Script
# Run this AFTER installing Flutter from https://flutter.dev/docs/get-started/install/windows

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  VoltRoute Mobile Setup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Step 1: Check Flutter
Write-Host "`n[1/5] Checking Flutter..." -ForegroundColor Yellow
try {
    $v = flutter --version 2>&1 | Select-Object -First 1
    Write-Host "Flutter found: $v" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Flutter not found. Install from https://flutter.dev/docs/get-started/install/windows" -ForegroundColor Red
    exit 1
}

# Step 2: Flutter doctor
Write-Host "`n[2/5] Running flutter doctor..." -ForegroundColor Yellow
flutter doctor

# Step 3: Install FlutterFire CLI
Write-Host "`n[3/5] Installing FlutterFire CLI..." -ForegroundColor Yellow
dart pub global activate flutterfire_cli
Write-Host "FlutterFire CLI installed" -ForegroundColor Green

# Step 4: Configure Firebase
Write-Host "`n[4/5] Configuring Firebase for voltroute-e972a..." -ForegroundColor Yellow
Write-Host "This will open a browser to authenticate with Google." -ForegroundColor Cyan
flutterfire configure --project=voltroute-e972a
Write-Host "Firebase configured!" -ForegroundColor Green

# Step 5: Get packages
Write-Host "`n[5/5] Installing Flutter packages..." -ForegroundColor Yellow
flutter pub get
Write-Host "Packages installed!" -ForegroundColor Green

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  Setup Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Add Google Maps API key in android/app/src/main/AndroidManifest.xml"
Write-Host "  2. Connect Android device or start emulator"
Write-Host "  3. Run: flutter run"
Write-Host "  4. Build APK: flutter build apk --release"
Write-Host ""
