# HUSH App Bundle Build Script for Windows
# Builds AAB and renames to hush.aab

Write-Host "`n🕊️  HUSH App Bundle Builder" -ForegroundColor Cyan
Write-Host "==========================`n" -ForegroundColor Cyan

Write-Host "Building RELEASE AAB for Play Store..." -ForegroundColor Yellow
flutter build appbundle --release

$sourceFile = "build\app\outputs\bundle\release\app-release.aab"
$targetFile = "build\app\outputs\bundle\release\hush.aab"

# Check if build succeeded
if (Test-Path $sourceFile) {
    # Rename the AAB
    if (Test-Path $targetFile) {
        Remove-Item $targetFile -Force
    }

    Move-Item -Path $sourceFile -Destination $targetFile -Force

    $fileInfo = Get-Item $targetFile
    $fileSizeMB = [math]::Round($fileInfo.Length / 1MB, 2)

    Write-Host "`n✅ App Bundle build successful!" -ForegroundColor Green
    Write-Host "📦 Output: $targetFile" -ForegroundColor Green
    Write-Host "📊 Size: $fileSizeMB MB" -ForegroundColor Green
    Write-Host "`nReady for Play Store submission! 🎉" -ForegroundColor Cyan
} else {
    Write-Host "`n❌ Build failed! AAB not found." -ForegroundColor Red
    exit 1
}

Write-Host "`n🕊️  HUSH App Bundle ready for deployment.`n" -ForegroundColor Cyan
