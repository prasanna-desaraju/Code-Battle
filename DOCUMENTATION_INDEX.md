# 📚 Documentation Index

Complete documentation for CodeGeek LeetCode Clone with self-hosted Judge0.

---

## 🚀 START HERE

### 1. **QUICK_START.md** ⭐ (Read This First!)
- 5-minute overview
- What each component does
- Common issues & fixes
- Key URLs to remember
- **Time to read: 5 minutes**

### 2. **README.md** 
- Full project documentation
- Quick start for local development
- Complete API endpoints reference
- Production deployment overview
- **Time to read: 15 minutes**

---

## 📖 Detailed Guides

### 3. **JUDGE0_SETUP_GUIDE.md** 🔧
Detailed explanation of every command your friend gave you:
- **Understanding Judge0 Commands** - Why each command exists
- **Judge0 Architecture** - How data flows through the system
- **Project Structure** - File organization explained
- **API Endpoints** - All endpoint formats with examples
- **Language ID Mapping** - Complete list of 60+ languages
- **Deployment Steps** - Production deployment instructions
- **Troubleshooting** - Solutions for 6 common issues
- **Monitoring & Maintenance** - Keep it running smoothly

**When to use:** 
- Don't understand a command? Read this
- Judge0 returns error? Check troubleshooting here
- Need to deploy to production? Follow step-by-step

**Time to read: 30 minutes**

### 4. **DEPLOYMENT_CHECKLIST.md** ✅
Complete checklist for deploying to Digital Ocean:
- Pre-deployment verification
- Step-by-step droplet setup
- Application deployment
- Post-deployment testing
- Production optimization
- Troubleshooting during deployment
- Maintenance schedule
- Rollback plan

**When to use:**
- Before deploying to production
- Print it out and check off each item
- Reference for troubleshooting issues

**Time to use: 1-2 hours for complete deployment**

### 5. **INTEGRATION_SUMMARY.md** 🔗
Technical summary of all fixes made:
- What was wrong with frontend-backend communication
- Specific code changes made
- Language ID mapping explanation
- API response structure documentation
- Testing procedures
- Architecture summary

**When to use:**
- Understand what was fixed
- Debug integration issues
- Reference for future modifications

**Time to read: 20 minutes**

---

## 🛠️ Technical Resources

### 6. **database-init.sql**
Database schema initialization script:
- Table creation for all entities
- Indexes for performance
- Sample data (commented out)

**When to use:**
- Database auto-migration fails
- Need to manually create tables
- Want sample data

**How to use:**
```bash
psql -U coding_user -d coding_platform < database-init.sql
```

### 7. **test-connectivity.sh** (Linux/Mac)
Bash script to verify all systems are working:
- Backend connectivity
- Judge0 connectivity
- Database connectivity
- Docker services
- Code execution testing

**When to use:**
- After deployment
- To verify everything works
- Before debugging issues

**How to use:**
```bash
bash test-connectivity.sh
```

### 8. **test-connectivity.ps1** (Windows)
PowerShell version of connectivity test

**When to use:**
- On Windows system
- Before declaring deployment complete

**How to use:**
```powershell
powershell -ExecutionPolicy Bypass -File test-connectivity.ps1
```

---

## 📋 Configuration Files

### **.env.example**
Template for environment variables:
- Database credentials
- Judge0 configuration
- Server settings
- JWT configuration

**When to use:**
- Setting up new environment
- Understanding configuration options

**How to use:**
```bash
cp backend/.env.example backend/.env
nano backend/.env  # Edit with your values
```

---

## 📂 File Structure

```
CodeGeek/
├── 📄 README.md                    ← Project overview & API reference
├── 📄 QUICK_START.md              ← START HERE! 5 min overview
├── 📄 JUDGE0_SETUP_GUIDE.md       ← Understand all commands & issues
├── 📄 DEPLOYMENT_CHECKLIST.md     ← Production deployment steps
├── 📄 INTEGRATION_SUMMARY.md      ← What was fixed & why
├── 📄 database-init.sql           ← Database schema
├── 📄 test-connectivity.sh        ← Linux/Mac test script
├── 📄 test-connectivity.ps1       ← Windows test script
│
├── backend/
│   ├── main.go                    ← Server entry point
│   ├── go.mod                     ← Go dependencies
│   ├── .env.example               ← Configuration template
│   ├── config/                    ← Configuration management
│   ├── database/                  ← DB connection & migrations
│   ├── models/                    ← Data structures
│   ├── handlers/                  ← HTTP request handlers
│   ├── services/                  ← Business logic
│   └── middleware/                ← Auth middleware
│
└── frontend/
    ├── index.html                 ← Main application
    ├── css/
    │   └── style.css              ← Styling
    └── js/
        ├── api.js                 ← API client
        ├── editor.js              ← Monaco editor setup
        └── main.js                ← Application logic
```

---

## 🎯 Quick Navigation Guide

**I want to...** → **Read this file:**

| Goal | File |
|------|------|
| Get started quickly | QUICK_START.md |
| Understand architecture | README.md |
| Know what each command does | JUDGE0_SETUP_GUIDE.md |
| Deploy to production | DEPLOYMENT_CHECKLIST.md |
| Understand code changes | INTEGRATION_SUMMARY.md |
| Check if everything works | test-connectivity.sh/.ps1 |
| Setup database manually | database-init.sql |
| Understand configuration | backend/.env.example |
| Understand API endpoints | README.md or JUDGE0_SETUP_GUIDE.md |
| Debug Judge0 issues | JUDGE0_SETUP_GUIDE.md → Troubleshooting |
| Debug connection issues | DEPLOYMENT_CHECKLIST.md → Troubleshooting |

---

## 📚 Reading Paths

### Path 1: Just Want to Run It (15 min)
1. QUICK_START.md (5 min)
2. README.md - Quick Start section (10 min)
3. Run local setup

### Path 2: Want to Deploy to Production (2 hours)
1. QUICK_START.md (5 min)
2. README.md (15 min)
3. JUDGE0_SETUP_GUIDE.md (30 min)
4. DEPLOYMENT_CHECKLIST.md (60+ min following steps)
5. Run test-connectivity script

### Path 3: Want to Understand Everything (1 hour)
1. QUICK_START.md (5 min)
2. INTEGRATION_SUMMARY.md (20 min)
3. JUDGE0_SETUP_GUIDE.md (30 min)
4. README.md (5 min)

### Path 4: Troubleshooting Issues (10-30 min)
1. Identify issue
2. Check QUICK_START.md → "Common Issues & Fixes"
3. If not found, check JUDGE0_SETUP_GUIDE.md → "Troubleshooting"
4. If deployment issue, check DEPLOYMENT_CHECKLIST.md → "Troubleshooting"
5. Run test-connectivity.sh to verify components

---

## 🔍 Key Concepts Explained

### Judge0
- **What it is:** Sandboxed code execution API (like a compiler in a box)
- **Why needed:** Safely run user code without compromising system
- **How it works:** Takes source code → compiles → executes → returns output
- **Find details:** JUDGE0_SETUP_GUIDE.md

### Go Backend
- **What it does:** 
  - Receives code from frontend
  - Fetches problems from database
  - Sends code to Judge0
  - Compares results
  - Returns to frontend
- **Find details:** README.md API section

### Monaco Editor
- **What it is:** VS Code's code editor (embedded in browser)
- **Why used:** Professional code editing experience
- **Support:** Syntax highlighting for 60+ languages
- **Find details:** frontend/js/editor.js comments

### PostgreSQL
- **What it is:** Relational database
- **What stored:** Problems, test cases, submissions, users
- **Why used:** Reliable, free, open-source
- **Find details:** database-init.sql

---

## 🆘 Help! I Need...

### Understanding
- Architecture? → README.md "Project Structure"
- How commands work? → JUDGE0_SETUP_GUIDE.md
- What was changed? → INTEGRATION_SUMMARY.md
- API formats? → README.md "API Endpoints"

### Deployment
- Step-by-step? → DEPLOYMENT_CHECKLIST.md
- Understand errors? → JUDGE0_SETUP_GUIDE.md "Troubleshooting"
- Verify working? → test-connectivity.sh

### Troubleshooting
- General issues? → QUICK_START.md "Common Issues"
- Judge0 problems? → JUDGE0_SETUP_GUIDE.md "Troubleshooting"
- Deployment issues? → DEPLOYMENT_CHECKLIST.md "Troubleshooting"
- Connection issues? → test-connectivity.sh output

---

## ⏱️ Time Estimates

| Document | Read Time | Use Time | Total |
|----------|-----------|----------|-------|
| QUICK_START.md | 5 min | - | 5 min |
| README.md | 15 min | - | 15 min |
| JUDGE0_SETUP_GUIDE.md | 30 min | - | 30 min |
| DEPLOYMENT_CHECKLIST.md | 20 min | 60 min | 80 min |
| INTEGRATION_SUMMARY.md | 20 min | - | 20 min |
| test-connectivity.sh | - | 5 min | 5 min |
| **Total** | **90 min** | **70 min** | **160 min** |

---

## 💡 Pro Tips

1. **Start with QUICK_START.md** - It's short and covers everything you need to know
2. **Print DEPLOYMENT_CHECKLIST.md** - Check items off as you go
3. **Keep JUDGE0_SETUP_GUIDE.md bookmarked** - You'll reference it often
4. **Save test-connectivity.sh somewhere handy** - Use after each change
5. **Read error messages carefully** - They tell you exactly what's wrong

---

## 📞 External Resources

- **Judge0 Official Docs:** https://ce.judge0.com/
- **Judge0 GitHub:** https://github.com/judge0/judge0
- **Judge0 Discord:** https://discord.com/invite/GRc3v6n
- **Go Documentation:** https://golang.org/doc/
- **PostgreSQL Docs:** https://www.postgresql.org/docs/
- **Monaco Editor:** https://microsoft.github.io/monaco-editor/

---

**Last Updated:** January 29, 2026  
**Total Documentation:** ~200KB  
**Status:** ✅ Complete and Production Ready

---

## 🎯 Next Step

**New here?** → Open **QUICK_START.md**  
**Ready to deploy?** → Open **DEPLOYMENT_CHECKLIST.md**  
**Got an error?** → Open **JUDGE0_SETUP_GUIDE.md** → Troubleshooting
