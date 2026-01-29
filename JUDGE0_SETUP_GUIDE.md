# Judge0 Self-Hosted LeetCode Clone - Complete Setup Guide

## 📋 Table of Contents
1. [Understanding Judge0 Commands](#understanding-judge0-commands)
2. [Judge0 Architecture](#judge0-architecture)
3. [Project Structure](#project-structure)
4. [API Endpoints](#api-endpoints)
5. [Language ID Mapping](#language-id-mapping)
6. [Deployment Steps](#deployment-steps)
7. [Troubleshooting](#troubleshooting)

---

## 🔍 Understanding Judge0 Commands

### Pre-requisite Commands (Run on Digital Ocean Droplet)

```bash
# Edit GRUB config for cgroup hierarchy compatibility
nano /etc/default/grub
```
**Add this line to `GRUB_CMDLINE_LINUX`:**
```
GRUB_CMDLINE_LINUX="systemd.unified_cgroup_hierarchy=0 systemd.legacy_systemd_cgroup_controller=yes"
```

**Why?** Judge0 uses `isolate` (a sandboxing tool) which requires the legacy cgroup controller for proper resource isolation.

```bash
# Update GRUB bootloader
update-grub

# Reboot the system
reboot
```

### Docker Installation

```bash
# Update package lists
apt update

# Install Docker and Docker Compose
apt install -y docker.io docker-compose

# Verify installations
docker --version
docker-compose --version

# Test Docker installation
docker run hello-world
```

### Judge0 Setup

```bash
# Navigate to root home directory
cd /root

# Download Judge0 v1.13.1 release
wget https://github.com/judge0/judge0/releases/download/v1.13.1/judge0-v1.13.1.zip

# Extract the archive
unzip judge0-v1.13.1.zip

# Enter the directory
cd judge0-v1.13.1

# Start Judge0 with Docker Compose (runs in background)
docker-compose up -d
```

### Testing Judge0 Installation

```bash
# Basic test: Submit Python code to Judge0
curl http://localhost:2358/submissions?wait=true \
  -H "Content-Type: application/json" \
  -d '{"source_code":"print(\"Hello Judge0\")","language_id":71}'
```

**Expected Response:**
```json
{
  "stdout": "Hello Judge0\n",
  "status": {
    "id": 3,
    "description": "Accepted"
  },
  "time": "0.001",
  "memory": 8192
}
```

---

## 🏗️ Judge0 Architecture

### System Components

```
┌─────────────────────────────────────────┐
│   Your LeetCode Clone Frontend (UI)     │
│      (Monaco Editor + React/Vue)        │
└────────────┬────────────────────────────┘
             │ HTTP
┌────────────▼────────────────────────────┐
│     Go Backend API Server (Port 8080)   │
│    - Problem Management                 │
│    - User Authentication                │
│    - Submission Handling                │
│    - Database Queries (PostgreSQL)      │
└────────────┬────────────────────────────┘
             │ HTTP
┌────────────▼────────────────────────────┐
│  Judge0 API Server (Port 2358)          │
│  - Code Compilation                     │
│  - Code Execution (Sandboxed)           │
│  - Resource Limits Enforcement          │
│  - 60+ Languages Support                │
└────────────┬────────────────────────────┘
             │
┌────────────▼────────────────────────────┐
│  Isolate Sandbox                        │
│  - Process Isolation                    │
│  - Memory Limits                        │
│  - Time Limits                          │
│  - File System Sandbox                  │
└─────────────────────────────────────────┘
```

### Data Flow

```
1. User writes code in Monaco Editor
   ↓
2. Frontend sends POST /api/run or /api/submit
   ↓
3. Go Backend:
   - Validates input
   - Fetches problem & test cases from PostgreSQL
   - Sends code to Judge0 for each test case
   ↓
4. Judge0:
   - Compiles code (if needed)
   - Executes in sandbox
   - Returns output/errors
   ↓
5. Go Backend:
   - Compares output with expected
   - Marks test as pass/fail
   - Returns results to frontend
   ↓
6. Frontend displays results
```

---

## 📁 Project Structure

```
CodeGeek/
├── backend/
│   ├── main.go                 # Server entry point
│   ├── go.mod                  # Go dependencies
│   ├── config/
│   │   └── config.go           # Configuration (Judge0 URL, DB credentials)
│   ├── database/
│   │   └── db.go               # PostgreSQL connection & migrations
│   ├── models/
│   │   ├── problem.go          # Problem struct
│   │   ├── testcase.go         # TestCase struct
│   │   ├── submission.go       # Submission struct
│   │   └── user.go             # User struct
│   ├── handlers/
│   │   ├── problem.go          # GET /problems, GET /problems/:id
│   │   ├── submission.go       # POST /submit, POST /run
│   │   ├── auth.go             # POST /login, POST /register
│   │   └── plagiarism.go       # Plagiarism detection
│   ├── services/
│   │   ├── judge0.go           # Judge0 API client
│   │   └── plagiarism.go       # Plagiarism service
│   └── middleware/
│       └── auth.go             # JWT authentication middleware
│
└── frontend/
    ├── index.html              # Main HTML (Monaco Editor)
    ├── css/
    │   └── style.css           # Styling
    └── js/
        ├── api.js              # API client functions
        ├── editor.js           # Monaco editor initialization
        └── main.js             # Problem loading & UI logic
```

---

## 🔗 API Endpoints

### Backend API (Your Go Server - Port 8080)

#### Public Endpoints

**Get All Problems**
```
GET /api/problems
Response:
{
  "problems": [
    {
      "id": 1,
      "title": "Two Sum",
      "description": "Find two numbers that add up to target",
      "difficulty": "easy",
      "time_limit": 1000,
      "memory_limit": 128000,
      "test_cases": [
        {
          "id": 1,
          "problem_id": 1,
          "input": "2 7 11 15\n9",
          "expected_output": "0 1",
          "is_sample": true
        }
      ]
    }
  ]
}
```

**Get Single Problem**
```
GET /api/problems/:id
Response:
{
  "problem": {
    "id": 1,
    "title": "Two Sum",
    ...same as above...
  }
}
```

**Run Code (Test with Sample Cases)**
```
POST /api/run
Request:
{
  "problem_id": 1,
  "language_id": 71,
  "source_code": "print('hello')"
}

Response:
{
  "submission_id": 0,
  "all_passed": true,
  "total_tests": 2,
  "passed_tests": 2,
  "test_results": [
    {
      "passed": true,
      "status": "Accepted",
      "time": 0.001,
      "memory": 8192,
      "stdout": "hello\n",
      "stderr": "",
      "compile_output": "",
      "expected_output": "hello",
      "input": "2 7 11 15\n9",
      "is_sample": true
    }
  ]
}
```

**Submit Code (Test with All Cases)**
```
POST /api/submit
Request:
{
  "problem_id": 1,
  "language_id": 71,
  "source_code": "print('hello')"
}

Response:
{
  "submission_id": 123,
  "all_passed": true,
  "total_tests": 5,
  "passed_tests": 5,
  "test_results": [...]
}
```

#### Authentication Endpoints

**Register**
```
POST /api/auth/register
Request:
{
  "username": "user1",
  "email": "user1@example.com",
  "password": "securepass123"
}

Response:
{
  "token": "jwt_token_here",
  "user": {"id": 1, "username": "user1"}
}
```

**Login**
```
POST /api/auth/login
Request:
{
  "email": "user1@example.com",
  "password": "securepass123"
}

Response:
{
  "token": "jwt_token_here",
  "user": {"id": 1, "username": "user1"}
}
```

### Judge0 API (Internal - Port 2358)

**Submit Code to Judge0** (Called internally by your backend)
```
POST http://localhost:2358/submissions?base64_encoded=true&wait=true
Request:
{
  "source_code": "base64_encoded_code",
  "language_id": 71,
  "stdin": "base64_encoded_input",
  "expected_output": "base64_encoded_expected",
  "cpu_time_limit": "1",
  "memory_limit": 128000,
  "wall_time_limit": "5"
}

Response:
{
  "stdout": "base64_encoded_stdout",
  "status": {"id": 3, "description": "Accepted"},
  "time": "0.001",
  "memory": 8192,
  "token": "submission_token"
}
```

**Get Submission Status**
```
GET http://localhost:2358/submissions/{token}
Response: {submission details}
```

**Get Available Languages**
```
GET http://localhost:2358/languages
Response: [{id: 71, name: "Python (3.8.1)"}, ...]
```

---

## 🗣️ Language ID Mapping

Judge0 Language IDs for Reference:

| Language | ID | Notes |
|----------|-------|-------|
| Python 3.8.1 | 71 | Recommended for Python |
| Python 2.7.17 | 70 | Legacy Python |
| Java (OpenJDK 13) | 62 | Recent Java |
| C++ (GCC 9.2.0) | 54 | Modern C++ |
| C (GCC 9.2.0) | 50 | Modern C |
| JavaScript (Node 12) | 63 | Node.js |
| Go (1.13.5) | 60 | Go lang |
| Rust (1.40.0) | 73 | Rust |
| Ruby (2.7.0) | 72 | Ruby |
| PHP (7.4.1) | 68 | PHP |
| Bash (5.0.0) | 46 | Shell Script |
| TypeScript (3.7.4) | 74 | TypeScript |
| C# (Mono 6.6) | 51 | C# |

**Get Complete List:**
```bash
curl http://localhost:2358/languages
```

---

## 🚀 Deployment Steps

### Step 1: Digital Ocean Droplet Setup (Initial)

```bash
# SSH into your droplet
ssh root@your_droplet_ip

# Run the cgroup and Docker setup commands (from "Understanding Judge0 Commands")
# This prepares the system for Judge0

# After reboot, verify cgroups
mount | grep cgroup
# Output should show: cgroup on /sys/fs/cgroup type cgroup2 (rw,nosuid,nodev,noexec,relatime)

# Or check the v1 hierarchy:
mount | grep cgroup | grep -v cgroup2
```

### Step 2: Install Judge0

```bash
cd /root
wget https://github.com/judge0/judge0/releases/download/v1.13.1/judge0-v1.13.1.zip
unzip judge0-v1.13.1.zip
cd judge0-v1.13.1

# Start Judge0 in background
docker-compose up -d

# Wait 30 seconds for startup
sleep 30

# Test Judge0
curl http://localhost:2358/about
# Should return version info
```

### Step 3: Database Setup

```bash
# Install PostgreSQL
apt install -y postgresql postgresql-contrib

# Start PostgreSQL
systemctl start postgresql
systemctl enable postgresql

# Create database and user
sudo -u postgres psql << EOF
CREATE DATABASE coding_platform;
CREATE USER coding_user WITH PASSWORD 'secure_password_123';
ALTER ROLE coding_user SET client_encoding TO 'utf8';
ALTER ROLE coding_user SET default_transaction_isolation TO 'read committed';
ALTER ROLE coding_user SET default_transaction_deferrable TO on;
ALTER ROLE coding_user SET timezone TO 'UTC';
GRANT ALL PRIVILEGES ON DATABASE coding_platform TO coding_user;
\q
EOF
```

### Step 4: Deploy Backend

```bash
# Install Go
curl -O https://dl.google.com/go/go1.21.0.linux-amd64.tar.gz
tar -C /usr/local -xzf go1.21.0.linux-amd64.tar.gz
export PATH=$PATH:/usr/local/go/bin

# Clone your project
cd /root
git clone <your_repo> CodeGeek
cd CodeGeek/backend

# Update config
nano config/config.go  # Update DB credentials and Judge0 URL

# Install dependencies
go mod download

# Build
go build -o coding-platform

# Run (or use systemd service)
./coding-platform
```

### Step 5: Deploy Frontend

```bash
# Copy frontend to web server (e.g., Nginx)
apt install -y nginx

# Copy files to /var/www/html
cp -r /root/CodeGeek/frontend/* /var/www/html/

# Configure Nginx to proxy API requests
nano /etc/nginx/sites-available/default
```

**Nginx Configuration:**
```nginx
server {
    listen 80;
    server_name _;

    root /var/www/html;
    index index.html;

    # Serve static files
    location ~ \.(js|css|html)$ {
        try_files $uri =404;
    }

    # Proxy API requests to Go backend
    location /api/ {
        proxy_pass http://localhost:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

```bash
# Start Nginx
systemctl start nginx
systemctl enable nginx
```

---

## 🔧 Troubleshooting Common Issues

### Issue 1: Judge0 returns "Internal Error"

**Causes & Solutions:**

```bash
# Check if Judge0 is running
docker ps | grep judge0

# View Judge0 logs
docker logs judge0-api-1  # Replace with actual container name

# Check if isolate is properly installed
docker exec judge0-api-1 isolate --version

# Common fix: Check cgroup configuration
mount | grep cgroup
# Should show v1 cgroup hierarchy (if you ran the GRUB commands)
```

### Issue 2: "Connection refused" to Judge0

```bash
# Check if port 2358 is open and listening
netstat -tlnp | grep 2358

# If not listening, restart docker-compose
cd /root/judge0-v1.13.1
docker-compose restart

# Check firewall
ufw allow 2358/tcp
```

### Issue 3: Database Connection Error

```bash
# Test PostgreSQL connection
psql -h localhost -U coding_user -d coding_platform -c "SELECT 1;"

# Check PostgreSQL is running
systemctl status postgresql

# View connection settings in Go config
grep "DB_HOST\|DB_USER\|DB_NAME" backend/config/config.go
```

### Issue 4: Empty Test Cases in Frontend

**Problem:** Frontend shows "No output" after running code

**Solution:**

1. Check API response format matches frontend expectations
2. Verify test cases are saved in database:
   ```bash
   psql -U coding_user -d coding_platform -c "SELECT * FROM test_cases LIMIT 5;"
   ```

3. Check backend is returning test_cases in problem object:
   ```bash
   curl http://localhost:8080/api/problems/1
   # Should include "test_cases" array
   ```

### Issue 5: Language ID Mismatch

**Problem:** Code submitted with wrong language_id won't compile

**Solution:**

```bash
# Get available languages in your Judge0 instance
curl http://localhost:2358/languages | jq '.[] | {id, name}'

# Update frontend language mapping in editor.js to match
# Ensure language_id in dropdown matches Judge0's IDs
```

### Issue 6: Submission takes too long / Times out

**Causes:**

- Judge0 queue is full → Wait or reduce max_queue_size in judge0.conf
- Code has infinite loop → Normal behavior, test case timeout kicks in
- System is overloaded → Monitor with `docker stats`

**Solution:**

```bash
# Check Judge0 queue status
curl http://localhost:2358/workers

# If queue is full:
cd /root/judge0-v1.13.1
nano judge0.conf
# Increase max_queue_size or max_submissions
docker-compose restart
```

---

## 📊 Monitoring and Maintenance

### Check System Health

```bash
# Judge0 status
docker ps
docker logs judge0-api-1 -f

# Go backend status (if running as systemd service)
systemctl status coding-platform

# Database
psql -U coding_user -d coding_platform -c "SELECT * FROM pg_stat_activity;"

# Docker resource usage
docker stats

# Server resources
htop
df -h
free -h
```

### Database Backups

```bash
# Backup
pg_dump -U coding_user -d coding_platform > backup_$(date +%Y%m%d_%H%M%S).sql

# Restore
psql -U coding_user -d coding_platform < backup_20240101_120000.sql
```

### Update Judge0

```bash
# Stop current instance
cd /root/judge0-v1.13.1
docker-compose down

# Download new version
cd /root
wget https://github.com/judge0/judge0/releases/download/v1.X.X/judge0-v1.X.X.zip
unzip judge0-v1.X.X.zip
cd judge0-v1.X.X

# Start new version
docker-compose up -d
```

---

## 🎯 Final Checklist Before Deployment

- [ ] Database created and user configured
- [ ] Go backend builds without errors: `go build`
- [ ] Frontend API base URL points to correct server
- [ ] Judge0 is running: `curl http://localhost:2358/about`
- [ ] Test Judge0 with sample code submission
- [ ] Backend can connect to database
- [ ] Backend can connect to Judge0
- [ ] All problems loaded in database
- [ ] Frontend can fetch and display problems
- [ ] Run and Submit buttons work end-to-end
- [ ] CORS is properly configured
- [ ] SSL/HTTPS is set up (for production)
- [ ] Firewall rules allow traffic on ports 80, 443, 2358, 5432

---

## 📞 Support & Resources

- Judge0 Docs: https://ce.judge0.com/
- Judge0 Discord: https://discord.com/invite/GRc3v6n
- Judge0 Examples: https://github.com/judge0/examples
- Go Documentation: https://go.dev/doc/
- PostgreSQL Docs: https://www.postgresql.org/docs/

