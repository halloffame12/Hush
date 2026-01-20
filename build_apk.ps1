# HUSH Build Script for Windows
# Builds APK and renames to hush.apk / hush-debug.apk

param(
    [Parameter(Mandatory=$false)]
    [ValidateSet("debug", "release")]
    [string]$BuildType = "release"
)

Write-Host "`n🕊️  HUSH Build Script" -ForegroundColor Cyan
Write-Host "==================`n" -ForegroundColor Cyan

# Build APK
if ($BuildType -eq "debug") {
    Write-Host "Building DEBUG APK..." -ForegroundColor Yellow
    flutter build apk --debug

    $sourceFile = "build\app\outputs\flutter-apk\app-debug.apk"
    $targetFile = "build\app\outputs\flutter-apk\hush-debug.apk"
} else {
    Write-Host "Building RELEASE APK..." -ForegroundColor Yellow
    flutter build apk --release

    $sourceFile = "build\app\outputs\flutter-apk\app-release.apk"
    $targetFile = "build\app\outputs\flutter-apk\hush.apk"
}

# Check if build succeeded
if (Test-Path $sourceFile) {
    # Rename the APK
    if (Test-Path $targetFile) {
        Remove-Item $targetFile -Force
    }

    Move-Item -Path $sourceFile -Destination $targetFile -Force

    $fileInfo = Get-Item $targetFile
    $fileSizeMB = [math]::Round($fileInfo.Length / 1MB, 2)

    Write-Host "`n✅ Build successful!" -ForegroundColor Green
    Write-Host "📦 Output: $targetFile" -ForegroundColor Green
    Write-Host "📊 Size: $fileSizeMB MB" -ForegroundColor Green
    Write-Host "`nTo install on device:" -ForegroundColor Cyan
    Write-Host "  adb install $targetFile" -ForegroundColor White
} else {
    Write-Host "`n❌ Build failed! APK not found." -ForegroundColor Red
    exit 1
}

Write-Host "`n🕊️  HUSH is ready.`n" -ForegroundColor Cyan
