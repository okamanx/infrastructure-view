# Flutter Installation Script for Windows
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Flutter SDK Installation Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Set installation directory
$flutterDir = "C:\src\flutter"
$flutterZip = "$env:TEMP\flutter_windows.zip"
$flutterUrl = "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.24.5-stable.zip"

# Check if Flutter already exists
if (Test-Path "$flutterDir\bin\flutter.bat") {
    Write-Host "Flutter is already installed at: $flutterDir" -ForegroundColor Green
    Write-Host "Checking version..." -ForegroundColor Yellow
    & "$flutterDir\bin\flutter.bat" --version
    exit 0
}

# Create directory
Write-Host "Creating installation directory: $flutterDir" -ForegroundColor Yellow
New-Item -ItemType Directory -Path "C:\src" -Force | Out-Null

# Download Flutter SDK
Write-Host ""
Write-Host "Downloading Flutter SDK (this may take a few minutes)..." -ForegroundColor Yellow
Write-Host "URL: $flutterUrl" -ForegroundColor Gray

try {
    $ProgressPreference = 'SilentlyContinue'
    Invoke-WebRequest -Uri $flutterUrl -OutFile $flutterZip -UseBasicParsing
    Write-Host "Download completed!" -ForegroundColor Green
} catch {
    Write-Host "Error downloading Flutter: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please download manually from: https://docs.flutter.dev/get-started/install/windows" -ForegroundColor Yellow
    exit 1
}

# Extract Flutter SDK
Write-Host ""
Write-Host "Extracting Flutter SDK..." -ForegroundColor Yellow
try {
    Expand-Archive -Path $flutterZip -DestinationPath "C:\src" -Force
    Write-Host "Extraction completed!" -ForegroundColor Green
} catch {
    Write-Host "Error extracting Flutter: $_" -ForegroundColor Red
    exit 1
}

# Clean up zip file
Remove-Item $flutterZip -Force

# Add to PATH
Write-Host ""
Write-Host "Adding Flutter to PATH..." -ForegroundColor Yellow
$currentPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($currentPath -notlike "*$flutterDir\bin*") {
    [Environment]::SetEnvironmentVariable("Path", "$currentPath;$flutterDir\bin", "User")
    Write-Host "Flutter added to PATH!" -ForegroundColor Green
    Write-Host ""
    Write-Host "IMPORTANT: Please restart your terminal/PowerShell for PATH changes to take effect!" -ForegroundColor Yellow
} else {
    Write-Host "Flutter is already in PATH" -ForegroundColor Green
}

# Verify installation
Write-Host ""
Write-Host "Verifying installation..." -ForegroundColor Yellow
if (Test-Path "$flutterDir\bin\flutter.bat") {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "Flutter installed successfully!" -ForegroundColor Green
    Write-Host "Location: $flutterDir" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Cyan
    Write-Host "1. Restart your terminal/PowerShell" -ForegroundColor White
    Write-Host "2. Run: flutter doctor" -ForegroundColor White
    Write-Host "3. Install any missing dependencies shown by flutter doctor" -ForegroundColor White
    Write-Host "4. Then run: flutter pub get" -ForegroundColor White
    Write-Host "5. Finally: flutter run" -ForegroundColor White
} else {
    Write-Host "Installation verification failed!" -ForegroundColor Red
    exit 1
}


