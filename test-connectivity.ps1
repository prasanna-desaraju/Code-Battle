# CodeGeek Connectivity Test Script (PowerShell - Windows)
# Run: powershell -ExecutionPolicy Bypass -File test-connectivity.ps1

Write-Host "======================================" -ForegroundColor Cyan
Write-Host "CodeGeek System Connectivity Test" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

$testCount = 0
$passCount = 0
$failCount = 0

# Function to test connectivity
function Test-Connection {
    param(
        [string]$Name,
        [string]$Url
    )
    
    $script:testCount++
    
    try {
        $response = Invoke-WebRequest -Uri $Url -TimeoutSec 5 -ErrorAction Stop
        if ($response.StatusCode -eq 200) {
            Write-Host "✓ $Name" -ForegroundColor Green
            $script:passCount++
            return $true
        }
    } catch {
        Write-Host "✗ $Name" -ForegroundColor Red
        $script:failCount++
        return $false
    }
}

Write-Host "Testing Backend Connectivity..." -ForegroundColor Yellow
Write-Host "==================================" -ForegroundColor Yellow
Test-Connection "Backend Server" "http://localhost:8080/api/problems"
Test-Connection "Backend Health Check" "http://localhost:8080"

Write-Host ""
Write-Host "Testing Judge0 Connectivity..." -ForegroundColor Yellow
Write-Host "==================================" -ForegroundColor Yellow
Test-Connection "Judge0 API Server" "http://localhost:2358/about"
Test-Connection "Judge0 Languages" "http://localhost:2358/languages"
Test-Connection "Judge0 Statuses" "http://localhost:2358/statuses"

Write-Host ""
Write-Host "Testing Docker Services..." -ForegroundColor Yellow
Write-Host "==================================" -ForegroundColor Yellow

# Check if Docker is installed
if (Get-Command docker -ErrorAction SilentlyContinue) {
    $dockerStatus = docker ps --filter "name=judge0" --format "{{.Names}}" 2>$null
    if ($dockerStatus) {
        Write-Host "✓ Docker Judge0 Container" -ForegroundColor Green
        $passCount++
    } else {
        Write-Host "✗ Docker Judge0 Container" -ForegroundColor Red
        Write-Host "  (Try: cd judge0-v1.13.1 && docker-compose up -d)" -ForegroundColor Gray
        $failCount++
    }
    $testCount++
} else {
    Write-Host "⚠ Docker not found" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Testing Judge0 Code Execution..." -ForegroundColor Yellow
Write-Host "==================================" -ForegroundColor Yellow

try {
    $body = @{
        source_code = 'print("test")'
        language_id = 71
    } | ConvertTo-Json

    $response = Invoke-WebRequest -Uri "http://localhost:2358/submissions?wait=true" `
        -Method POST `
        -ContentType "application/json" `
        -Body $body `
        -TimeoutSec 10 `
        -ErrorAction Stop

    if ($response.Content -like "*stdout*") {
        Write-Host "✓ Judge0 Code Execution" -ForegroundColor Green
        $passCount++
    } else {
        Write-Host "✗ Judge0 Code Execution (Invalid Response)" -ForegroundColor Red
        $failCount++
    }
} catch {
    Write-Host "✗ Judge0 Code Execution" -ForegroundColor Red
    Write-Host "  Error: $($_.Exception.Message)" -ForegroundColor Gray
    $failCount++
}
$testCount++

Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "Test Summary" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "Total Tests: $testCount"
Write-Host "Passed: $passCount" -ForegroundColor Green
Write-Host "Failed: $failCount" -ForegroundColor Red
Write-Host ""

if ($failCount -eq 0) {
    Write-Host "✓ All systems operational!" -ForegroundColor Green
    exit 0
} else {
    Write-Host "✗ Some systems are not responding" -ForegroundColor Red
    Write-Host ""
    Write-Host "Troubleshooting Tips:" -ForegroundColor Yellow
    Write-Host "1. Backend not responding?" -ForegroundColor Yellow
    Write-Host "   - Check if Go server is running: cd backend && go run main.go" -ForegroundColor Gray
    Write-Host ""
    Write-Host "2. Judge0 not responding?" -ForegroundColor Yellow
    Write-Host "   - Check if running: docker ps | grep judge0" -ForegroundColor Gray
    Write-Host "   - Check logs: docker logs judge0-api-1" -ForegroundColor Gray
    Write-Host "   - Restart: cd judge0-v1.13.1 && docker-compose restart" -ForegroundColor Gray
    Write-Host ""
    Write-Host "3. Run Judge0 in Docker?" -ForegroundColor Yellow
    Write-Host "   - cd judge0-v1.13.1" -ForegroundColor Gray
    Write-Host "   - docker-compose up -d" -ForegroundColor Gray
    Write-Host ""
    exit 1
}
