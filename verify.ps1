# HUSH Project Verification Script
# Checks if everything is ready for production

Write-Host "`n🕊️  HUSH Project Verification" -ForegroundColor Cyan
Write-Host "===========================`n" -ForegroundColor Cyan

$allGood = $true

# Check 1: Flutter environment
Write-Host "Checking Flutter environment..." -ForegroundColor Yellow
$flutterVersion = flutter --version 2>&1 | Select-String "Flutter"
if ($flutterVersion) {
    Write-Host "  ✅ Flutter installed: $flutterVersion" -ForegroundColor Green
} else {
    Write-Host "  ❌ Flutter not found" -ForegroundColor Red
    $allGood = $false
}

# Check 2: Source files exist
Write-Host "`nChecking source files..." -ForegroundColor Yellow
$requiredFiles = @(
    "lib\main.dart",
    "lib\config\app_config.dart",
    "lib\theme\hush_theme.dart",
    "lib\navigation\app_router.dart",
    "lib\providers\socket_provider.dart",
    "lib\providers\user_session_provider.dart",
    "lib\providers\message_provider.dart",
    "lib\providers\room_provider.dart",
    "lib\screens\splash_screen.dart",
    "lib\screens\anonymous_entry_screen.dart",
    "lib\screens\lobby_screen.dart",
    "lib\screens\chat_room_screen.dart",
    "backend\server.js",
    "backend\package.json"
)

foreach ($file in $requiredFiles) {
    if (Test-Path $file) {
        Write-Host "  ✅ $file" -ForegroundColor Green
    } else {
        Write-Host "  ❌ $file missing" -ForegroundColor Red
        $allGood = $false
    }
}

# Check 3: Android configuration
Write-Host "`nChecking Android configuration..." -ForegroundColor Yellow
$buildGradle = Get-Content "android\app\build.gradle.kts" -Raw

if ($buildGradle -match 'applicationId = "com.hush.app"') {
    Write-Host "  ✅ Package name: com.hush.app" -ForegroundColor Green
} else {
    Write-Host "  ❌ Package name not set correctly" -ForegroundColor Red
    $allGood = $false
}

if ($buildGradle -match 'minSdk = 21') {
    Write-Host "  ✅ minSdk: 21" -ForegroundColor Green
} else {
    Write-Host "  ⚠️  minSdk not set to 21" -ForegroundColor Yellow
}

if ($buildGradle -match 'targetSdk = 35') {
    Write-Host "  ✅ targetSdk: 35" -ForegroundColor Green
} else {
    Write-Host "  ⚠️  targetSdk not set to 35" -ForegroundColor Yellow
}

# Check 4: Build artifacts
Write-Host "`nChecking build artifacts..." -ForegroundColor Yellow
$debugApk = "build\app\outputs\flutter-apk\hush-debug.apk"
if (Test-Path $debugApk) {
    $apkSize = [math]::Round((Get-Item $debugApk).Length / 1MB, 2)
    Write-Host "  ✅ Debug APK exists: $apkSize MB" -ForegroundColor Green
} else {
    Write-Host "  ⚠️  Debug APK not built yet (run .\build_apk.ps1 -BuildType debug)" -ForegroundColor Yellow
}

$releaseApk = "build\app\outputs\flutter-apk\hush.apk"
if (Test-Path $releaseApk) {
    $apkSize = [math]::Round((Get-Item $releaseApk).Length / 1MB, 2)
    Write-Host "  ✅ Release APK exists: $apkSize MB" -ForegroundColor Green
} else {
    Write-Host "  ⚠️  Release APK not built (run .\build_apk.ps1 -BuildType release)" -ForegroundColor Yellow
}

# Check 5: Backend dependencies
Write-Host "`nChecking backend..." -ForegroundColor Yellow
if (Test-Path "backend\node_modules") {
    Write-Host "  ✅ Backend dependencies installed" -ForegroundColor Green
} else {
    Write-Host "  ⚠️  Backend dependencies not installed (run: cd backend; npm install)" -ForegroundColor Yellow
}

# Check 6: Flutter dependencies
Write-Host "`nChecking Flutter dependencies..." -ForegroundColor Yellow
if (Test-Path ".dart_tool") {
    Write-Host "  ✅ Flutter dependencies resolved" -ForegroundColor Green
} else {
    Write-Host "  ⚠️  Flutter dependencies not resolved (run: flutter pub get)" -ForegroundColor Yellow
}

# Check 7: Documentation
Write-Host "`nChecking documentation..." -ForegroundColor Yellow
$docs = @("README.md", "DEPLOYMENT.md", "PROJECT_STATUS.md", "QUICKSTART.md")
foreach ($doc in $docs) {
    if (Test-Path $doc) {
        Write-Host "  ✅ $doc" -ForegroundColor Green
    } else {
        Write-Host "  ❌ $doc missing" -ForegroundColor Red
    }
}

# Final summary
Write-Host "`n" -NoNewline
if ($allGood) {
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Green
    Write-Host "✅ ALL SYSTEMS GO! HUSH IS READY! 🕊️" -ForegroundColor Green
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Green
    Write-Host "`nNext steps:" -ForegroundColor Cyan
    Write-Host "1. Start backend: cd backend; npm start" -ForegroundColor White
    Write-Host "2. Run app: flutter run" -ForegroundColor White
    Write-Host "3. Test features" -ForegroundColor White
    Write-Host "4. Deploy to production" -ForegroundColor White
    Write-Host "`nSee QUICKSTART.md for detailed instructions.`n" -ForegroundColor Cyan
} else {
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Red
    Write-Host "⚠️  SOME ISSUES FOUND" -ForegroundColor Red
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Red
    Write-Host "`nPlease fix the issues marked with ❌ above.`n" -ForegroundColor Yellow
}

Write-Host ""
