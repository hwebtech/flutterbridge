<#
.SYNOPSIS
Installs FlutterBridge and adds it to the system PATH.

.DESCRIPTION
This script automatically runs `dart pub global activate flutterbridge`
and ensures that the pub cache directory is added to the user's PATH environment variable.
#>

Write-Host "Installing FlutterBridge..." -ForegroundColor Cyan

# Check if dart is available
if (-not (Get-Command "dart" -ErrorAction SilentlyContinue)) {
    Write-Host "Error: 'dart' command not found. Please install Flutter/Dart first." -ForegroundColor Red
    exit 1
}

# Run global activation
$process = Start-Process -FilePath "dart" -ArgumentList "pub global activate flutterbridge" -NoNewWindow -Wait -PassThru
if ($process.ExitCode -ne 0) {
    Write-Host "Failed to install FlutterBridge via pub." -ForegroundColor Red
    exit 1
}

# Add Pub Cache to PATH if not already present
$pubCachePath = Join-Path $env:LOCALAPPDATA "Pub\Cache\bin"
if ($env:Path -notmatch [regex]::Escape($pubCachePath)) {
    Write-Host "Adding Pub Cache to User PATH..." -ForegroundColor Yellow
    $userPath = [Environment]::GetEnvironmentVariable("Path", [EnvironmentVariableTarget]::User)
    $newPath = "$userPath;$pubCachePath"
    [Environment]::SetEnvironmentVariable("Path", $newPath, [EnvironmentVariableTarget]::User)
    $env:Path += ";$pubCachePath"
}

Write-Host "FlutterBridge installed successfully! Run 'flutterbridge doctor' to get started." -ForegroundColor Green
