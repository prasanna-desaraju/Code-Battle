# ⚙️ Windows Setup Guide - CodeGeek

## Prerequisites Installation

### 1. Go Programming Language

**Easiest Method (GUI Installer):**
```
1. Visit: https://go.dev/dl/
2. Download: go1.21.0.windows-amd64.msi (or latest)
3. Run installer (double-click)
4. Follow prompts
5. Restart PowerShell/CMD
6. Verify: `go version` in new terminal
```

**Alternative (Command):**
```powershell
# Download and install (as Administrator)
$url = "https://go.dev/dl/go1.21.0.windows-amd64.msi"
$installer = "$env:TEMP\go-installer.msi"
Invoke-WebRequest -Uri $url -OutFile $installer
msiexec /i $installer /qn /norestart
```

### 2. PostgreSQL Database

**Windows Installation:**
```
1. Visit: https://www.postgresql.org/download/windows/
2. Download: Windows x86-64 installer
3. Run installer (double-click)
4. Set password for 'postgres' user
5. Use default port: 5432
6. Complete installation
```

**After Installation:**
```powershell
# Open PostgreSQL command line
psql -U postgres

# Create database and user
CREATE DATABASE coding_platform;
CREATE USER coding_user WITH PASSWORD 'secure_password_123';
ALTER USER coding_user WITH CREATEDB;
\q
```

### 3. Docker Desktop

**Installation:**
```
1. Visit: https://www.docker.com/products/docker-desktop
2. Download for Windows
3. Run installer
4. Follow prompts (may need Windows Hyper-V enabled)
5. Restart computer if prompted
6. Verify: `docker --version` in PowerShell
```

---

## Quick Start on Windows (5 minutes)

### Step 1: Start Judge0 (Code Sandbox)

```powershell
# You need to have downloaded Judge0 first
# From: https://github.com/judge0/judge0/releases/download/v1.13.1/judge0-v1.13.1.zip

cd C:\path\to\judge0-v1.13.1
docker-compose up -d

# Verify it's running
curl http://localhost:2358/about
```

### Step 2: Start Backend

```powershell
cd C:\Users\asus\CodeGeek

# Option A: Run the helper script
powershell -ExecutionPolicy Bypass -File run-backend.ps1

# Option B: Manual (set PATH then run)
$env:Path += ";C:\Program Files\Go\bin"
cd backend
go mod download
go run main.go

# You should see: "Listening on :8080"
```

### Step 3: Start Frontend

```powershell
# In a new PowerShell window
cd C:\Users\asus\CodeGeek\frontend
python -m http.server 3000

# Open browser to http://localhost:3000
```

---

## Troubleshooting on Windows

### Problem: `go` command not found

**Solution:**
```powershell
# Add Go to current session
$env:Path += ";C:\Program Files\Go\bin"

# Verify
go version

# To make permanent, add to System Environment Variables:
# 1. Press: Windows Key + X
# 2. Select: System
# 3. Click: Advanced system settings
# 4. Click: Environment Variables
# 5. Under "System variables", click Path
# 6. Click Edit
# 7. Click New
# 8. Add: C:\Program Files\Go\bin
# 9. Click OK three times
# 10. Restart PowerShell/CMD
```

### Problem: PostgreSQL not running

```powershell
# Check service status
Get-Service postgresql* | Format-Table Name, Status

# Start PostgreSQL if stopped
Start-Service postgresql-x64-14  # Version number may differ

# Connect to verify
psql -U coding_user -d coding_platform -c "SELECT 1;"
```

### Problem: Docker containers not starting

```powershell
# Check Docker status
docker ps

# Check Docker daemon
docker info

# If not running, start Docker Desktop application manually
# Or restart Docker service
Restart-Service Docker
```

### Problem: Backend won't start (Dependencies failing)

```powershell
cd C:\Users\asus\CodeGeek\backend

# Clear cache
go clean -cache
go clean -modcache

# Download dependencies with verbose output
go mod download -v

# Try running again
go run main.go
```

---

## Helper Scripts

### run-backend.ps1
Located at: `C:\Users\asus\CodeGeek\run-backend.ps1`

**Usage:**
```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\asus\CodeGeek\run-backend.ps1
```

**What it does:**
- Adds Go to PATH
- Verifies Go installation
- Downloads dependencies
- Starts backend server

### run-all-local.ps1
Create this file to start everything at once:

```powershell
# Save as: C:\Users\asus\CodeGeek\run-all-local.ps1

Write-Host "Starting CodeGeek Local Development" -ForegroundColor Green
Write-Host ""

# Start Judge0 in background
Write-Host "1. Starting Judge0..." -ForegroundColor Yellow
cd "C:\path\to\judge0-v1.13.1"
docker-compose up -d
Start-Sleep -Seconds 5

# Start Backend in new window
Write-Host "2. Opening Backend terminal..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$pwd/../backend'; `$env:Path += ';C:\Program Files\Go\bin'; go mod download; go run main.go"
Start-Sleep -Seconds 3

# Start Frontend in new window
Write-Host "3. Opening Frontend terminal..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$pwd/../frontend'; python -m http.server 3000"

Write-Host ""
Write-Host "Services starting..." -ForegroundColor Green
Write-Host "Frontend:    http://localhost:3000" -ForegroundColor Cyan
Write-Host "Backend:     http://localhost:8080" -ForegroundColor Cyan
Write-Host "Judge0:      http://localhost:2358" -ForegroundColor Cyan
Write-Host ""
Write-Host "Waiting 10 seconds then opening frontend..." -ForegroundColor Yellow
Start-Sleep -Seconds 10
Start-Process "http://localhost:3000"
```

**Usage:**
```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\asus\CodeGeek\run-all-local.ps1
```

---

## Environment Variables Setup (Permanent)

### Method 1: GUI (Easiest)
```
1. Press: Windows Key + X
2. Select: System
3. Click: Advanced system settings
4. Click: Environment Variables
5. Under "System variables", click: New
   Variable name:  GOPATH
   Variable value: C:\Users\<username>\go
6. Click: New again
   Variable name:  GOROOT
   Variable value: C:\Program Files\Go
7. Edit "Path" and add: C:\Program Files\Go\bin
8. Click OK and restart terminals
```

### Method 2: PowerShell (Admin)
```powershell
# Run as Administrator
[Environment]::SetEnvironmentVariable("GOPATH", "C:\Users\$env:USERNAME\go", "User")
[Environment]::SetEnvironmentVariable("Path", $env:Path + ";C:\Program Files\Go\bin", "User")
```

### Verify Setup
```powershell
Write-Host "GOPATH: $env:GOPATH"
Write-Host "GOROOT: $env:GOROOT"
go version
go env
```

---

## Installing Dependencies Manually

### If `go mod download` fails:

```powershell
cd C:\Users\asus\CodeGeek\backend

# Check go.mod file
cat go.mod

# Try individual modules
go get -v github.com/gin-gonic/gin
go get -v github.com/gorm.io/driver/postgres
go get -v github.com/gorm.io/gorm
go get -v github.com/joho/godotenv

# Then try full build
go build -o coding-platform.exe
go run main.go
```

---

## Verification Checklist

After setup, verify everything works:

```powershell
Write-Host "Verifying CodeGeek Setup" -ForegroundColor Cyan
Write-Host ""

# Check Go
$goVersion = go version
Write-Host "Go:     ✓ $goVersion"

# Check Docker
$dockerVersion = docker --version
Write-Host "Docker: ✓ $dockerVersion"

# Check PostgreSQL
$psqlVersion = psql --version 2>$null
if ($psqlVersion) { Write-Host "PostgreSQL: ✓ $psqlVersion" }

# Check Judge0
$judge0Status = curl http://localhost:2358/about 2>$null
if ($judge0Status) { Write-Host "Judge0: ✓ Running on port 2358" }

# Check Backend
$backendStatus = curl http://localhost:8080/api/problems 2>$null
if ($backendStatus) { Write-Host "Backend: ✓ Running on port 8080" }

# Check Frontend
Write-Host ""
Write-Host "Frontend: Open http://localhost:3000 in browser"
```

---

## Common Issues & Solutions

| Issue | Solution |
|-------|----------|
| Go not found | Add `C:\Program Files\Go\bin` to PATH, restart terminal |
| PostgreSQL won't start | Check Windows Services: `services.msc` |
| Port 8080 already in use | Change backend port in `backend/.env` |
| Docker won't start | Enable Hyper-V in Windows, restart |
| Module not found errors | Run `go mod download` and `go mod tidy` |
| Permission denied | Run PowerShell as Administrator |

---

## Next Steps

1. ✅ Install Go
2. ✅ Install PostgreSQL  
3. ✅ Install Docker
4. ✅ Verify installations
5. ⬜ Read QUICK_START.md
6. ⬜ Start Judge0: `docker-compose up -d`
7. ⬜ Start Backend: `run-backend.ps1`
8. ⬜ Start Frontend: `python -m http.server 3000`
9. ⬜ Test at http://localhost:3000

---

## Resources

- **Go Download:** https://go.dev/dl/
- **PostgreSQL Download:** https://www.postgresql.org/download/windows/
- **Docker Desktop:** https://www.docker.com/products/docker-desktop
- **Judge0 Docs:** https://ce.judge0.com/
- **Go Docs:** https://golang.org/doc/

---

**Need help?** Check DOCUMENTATION_INDEX.md for all available guides.
