#!/usr/bin/env pwsh
# CodeGeek Backend Startup Script for Windows

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "CodeGeek Backend Startup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Add Go to PATH if not already there
$goPath = "C:\Program Files\Go\bin"
if (-not ($env:Path -like "*$goPath*")) {
    $env:Path += ";$goPath"
    Write-Host "✓ Go path added to environment" -ForegroundColor Green
}

# Verify Go is installed
try {
    $goVersion = & go.exe version
    Write-Host "✓ Go installed: $goVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Go not found. Please install from https://go.dev/dl/" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Starting backend server..." -ForegroundColor Yellow
Write-Host "(Press Ctrl+C to stop)"
Write-Host ""

# Navigate to backend directory
cd "c:\Users\asus\CodeGeek\backend"

# Download dependencies
Write-Host "Downloading dependencies..." -ForegroundColor Yellow
& go.exe mod download

# Run the backend
Write-Host "Starting server..." -ForegroundColor Yellow
& go.exe run main.go
