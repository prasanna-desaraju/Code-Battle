# 🎯 CodeGeek - Quick Start Guide

## 📋 What You Have

A complete **LeetCode-like coding interview platform** with:
- ✅ **Frontend**: Monaco Editor (VS Code's editor) + Problem browser
- ✅ **Backend**: Go REST API server
- ✅ **Judge0**: Self-hosted code execution engine (60+ languages)
- ✅ **Database**: PostgreSQL for problems, test cases, submissions

---

## 🔍 Understanding the Flow

```
You write code in Monaco Editor
         ↓
Frontend sends to Go Backend (http://localhost:8080)
         ↓
Backend fetches problem & test cases from PostgreSQL
         ↓
Backend sends code to Judge0 (http://localhost:2358)
         ↓
Judge0 compiles & executes in sandbox
         ↓
Backend compares output with expected
         ↓
Frontend displays: ✓ Passed or ✗ Failed
```

---

## 🚀 Get Started in 5 Minutes

### Prerequisites (Install First)
- **Go** (https://golang.org/dl/)
- **Docker Desktop** (https://www.docker.com/products/docker-desktop)
- **PostgreSQL** (https://www.postgresql.org/download/)
- **Git** (https://git-scm.com/)

### Step 1: Start Judge0 (Code Sandbox)
```bash
# Skip if already running
cd /root/judge0-v1.13.1  # or wherever you extracted it
docker-compose up -d

# Verify it's running
curl http://localhost:2358/about
```

### Step 2: Start Database
```bash
# Make sure PostgreSQL is running (should auto-start on most systems)
psql coding_platform -U coding_user

# If not running, start it:
# Linux: sudo systemctl start postgresql
# Mac: brew services start postgresql
# Windows: Use PostgreSQL service in Services app
```

### Step 3: Start Go Backend
```bash
cd CodeGeek/backend
go run main.go

# You should see: "Listening on :8080"
```

### Step 4: Open Frontend
```bash
# In another terminal, serve the frontend
cd CodeGeek/frontend

# Option A: Python
python -m http.server 3000

# Option B: Node.js
npx live-server

# Then open browser to http://localhost:3000
```

### Step 5: Test It!
```bash
# In browser console, check for errors:
F12 → Console tab

# Try:
1. Sidebar should show problems (if any added to DB)
2. Select a problem
3. Click "Run Code" with Python code like: print("hello")
4. See results
```

---

## 🔧 Key URLs to Remember

| Service | URL | Purpose |
|---------|-----|---------|
| **Frontend** | http://localhost:3000 | Your IDE (Monaco Editor) |
| **Backend API** | http://localhost:8080 | Problem/submission endpoints |
| **Judge0** | http://localhost:2358 | Code execution API |
| **PostgreSQL** | localhost:5432 | Database (psql client) |

---

## 📁 Important Files to Know

| File | Purpose | When to Edit |
|------|---------|--------------|
| `backend/.env` | Database & Judge0 config | Change credentials |
| `frontend/js/api.js` | API base URL | Change when deploying |
| `backend/main.go` | Server startup | Add/remove routes |
| `JUDGE0_SETUP_GUIDE.md` | Judge0 setup details | Understand cgroups, volumes |
| `README.md` | Project documentation | Deployment instructions |

---

## ❓ Common Issues & Fixes

### ❌ "Cannot connect to backend"
```bash
# Check backend is running
curl http://localhost:8080/api/problems

# Check api.js has correct URL
cat frontend/js/api.js | grep API_BASE
```

### ❌ "Judge0 returns 'Internal Error'"
```bash
# Check Judge0 is running
docker ps | grep judge0

# View Judge0 logs
docker logs judge0-api-1

# Restart Judge0
docker-compose restart
```

### ❌ "Cannot connect to database"
```bash
# Check PostgreSQL is running
psql -U coding_user -d coding_platform -c "SELECT 1;"

# Check .env credentials match
cat backend/.env | grep DB_
```

### ❌ "Code doesn't execute / No test cases"
```bash
# Check problems exist in database
psql -U coding_user -d coding_platform -c "SELECT * FROM problems LIMIT 1;"

# Check test cases exist
psql -U coding_user -d coding_platform -c "SELECT * FROM test_cases LIMIT 1;"

# If empty, run database-init.sql or add problems manually
```

---

## 🎓 What Each Component Does

### **Frontend (index.html + js/)**
- Displays problem list
- Shows problem description
- Provides Monaco code editor
- Sends code to backend for testing/submission

### **Backend (Go server)**
- Receives code from frontend
- Fetches problem & test cases from database
- Sends code to Judge0 for execution
- Compares results with expected output
- Returns pass/fail to frontend

### **Judge0 (Docker container)**
- Compiles code (if needed)
- Executes code in isolated sandbox
- Enforces time/memory limits
- Returns stdout/stderr
- **Never has access to frontend or database!**

### **PostgreSQL (Database)**
- Stores problems
- Stores test cases
- Stores user submissions
- Stores user accounts

---

## 🗣️ Language Support

Judge0 supports 60+ languages. Your frontend has shortcuts for:

```javascript
// From main.js - getLanguageId() function
71  = Python 3.8
62  = Java 13
54  = C++ 9.2
50  = C 9.2
63  = JavaScript (Node 12)
60  = Go 1.13
73  = Rust 1.40
51  = C# (Mono)
72  = Ruby 2.7
68  = PHP 7.4
46  = Bash 5.0
74  = TypeScript 3.7
```

**Get full list:**
```bash
curl http://localhost:2358/languages
```

---

## 📊 Adding Test Problems

### Option 1: Direct SQL Insert
```bash
psql -U coding_user -d coding_platform << EOF
INSERT INTO problems (title, description, difficulty) VALUES
('Two Sum', 'Find two numbers that add to target', 'easy'),
('Reverse String', 'Reverse the input string', 'easy');

-- Get problem IDs
SELECT id, title FROM problems;

-- Add test cases for problem 1
INSERT INTO test_cases (problem_id, input, expected_output, is_sample) VALUES
(1, '2 7 11 15\n9', '0 1', true),
(1, '3 2 4\n6', '1 2', true);
EOF
```

### Option 2: GUI
- Build an admin panel
- Add form to create problems via API endpoint
- See `backend/handlers/problem.go` for `CreateProblem` handler

---

## 🚀 Deploying to Digital Ocean

### Complete Instructions: See `DEPLOYMENT_CHECKLIST.md`

Quick overview:
1. **Setup droplet** with cgroups config (REQUIRED!)
2. **Install Docker** and start Judge0
3. **Install PostgreSQL** and create database
4. **Clone repo** and configure `.env`
5. **Build backend** and start service
6. **Configure Nginx** to serve frontend + proxy API
7. **Test everything** with provided test scripts

---

## 🧪 Test Scripts Provided

```bash
# Linux/Mac - Test all connectivity
bash test-connectivity.sh

# Windows - Test all connectivity (PowerShell)
powershell -ExecutionPolicy Bypass -File test-connectivity.ps1

# Manual test
curl http://localhost:2358/submissions?wait=true \
  -H "Content-Type: application/json" \
  -d '{"source_code":"print(\"hello\")","language_id":71}'
```

---

## 📖 Documentation Files

| File | Contains |
|------|----------|
| **README.md** | Project overview, quick start, API reference |
| **JUDGE0_SETUP_GUIDE.md** | Judge0 commands explained, troubleshooting |
| **DEPLOYMENT_CHECKLIST.md** | Step-by-step deployment with verification |
| **database-init.sql** | Database schema and sample data |
| **test-connectivity.sh** | Bash script to verify all systems |
| **test-connectivity.ps1** | PowerShell script for Windows |

---

## 🎯 Your Next Steps

1. ✅ Read this file (you're here!)
2. ⬜ Start Judge0: `docker-compose up -d`
3. ⬜ Start Backend: `go run main.go`
4. ⬜ Start Frontend: `python -m http.server 3000`
5. ⬜ Open http://localhost:3000 and test
6. ⬜ Read `DEPLOYMENT_CHECKLIST.md` to deploy to droplet

---

## 💡 Tips

- **For debugging:** Open DevTools (F12) and check Console tab for frontend errors
- **For backend logs:** Check terminal running `go run main.go`
- **For Judge0 issues:** Check `docker logs judge0-api-1`
- **For database:** Use `psql` command to query PostgreSQL
- **For production:** Use systemd services instead of manual commands

---

## 🆘 Help!

**Issue not listed above?**

1. Check **JUDGE0_SETUP_GUIDE.md** → Troubleshooting section
2. Check **README.md** → Troubleshooting section
3. Search existing issues on GitHub
4. Ask on Judge0 Discord: https://discord.com/invite/GRc3v6n

---

**Ready to code?** Open http://localhost:3000 now! 🎉

Questions about **which Judge0 command does what**? See JUDGE0_SETUP_GUIDE.md - it explains every command in detail.
