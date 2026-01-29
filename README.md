# CodeGeek - LeetCode Clone with Self-Hosted Judge0

A full-stack coding interview platform built with Go backend, PostgreSQL, and Monaco Editor frontend. Uses Judge0 for sandboxed code execution.

## 📁 Project Structure

```
CodeGeek/
├── backend/                    # Go server
│   ├── main.go                # Entry point (starts on port 8080)
│   ├── go.mod                 # Go dependencies
│   ├── .env.example           # Environment variables template
│   ├── config/                # Configuration management
│   ├── database/              # PostgreSQL connection & migrations
│   ├── models/                # Data models
│   ├── handlers/              # HTTP request handlers
│   ├── services/              # Business logic (Judge0 integration)
│   └── middleware/            # Authentication middleware
│
├── frontend/                  # HTML/CSS/JavaScript
│   ├── index.html             # Main application
│   ├── css/
│   │   └── style.css          # Styling
│   └── js/
│       ├── api.js             # API client functions
│       ├── editor.js          # Monaco editor setup
│       └── main.js            # Application logic
│
└── docs/
    └── JUDGE0_SETUP_GUIDE.md  # Detailed deployment guide
```

## 🚀 Quick Start (Local Development)

### Prerequisites

- Go 1.19+ ([Download](https://golang.org/dl/))
- PostgreSQL 12+ ([Download](https://www.postgresql.org/download/))
- Docker & Docker Compose ([Download](https://www.docker.com/products/docker-desktop))
- Git

### 1. Clone Repository

```bash
cd /path/to/your/workspace
git clone <your-repo-url> CodeGeek
cd CodeGeek
```

### 2. Setup PostgreSQL Database

```bash
# Create database and user
createdb coding_platform
createuser coding_user
psql coding_platform -c "ALTER USER coding_user WITH PASSWORD 'secure_password_123';"
```

### 3. Setup Judge0 (Local Docker)

```bash
# Create a directory for Judge0
mkdir -p ~/judge0
cd ~/judge0

# Download Judge0
wget https://github.com/judge0/judge0/releases/download/v1.13.1/judge0-v1.13.1.zip
unzip judge0-v1.13.1.zip
cd judge0-v1.13.1

# Start Judge0 services
docker-compose up -d

# Wait 30 seconds for startup
sleep 30

# Test Judge0 is running
curl http://localhost:2358/about
```

### 4. Setup Go Backend

```bash
cd CodeGeek/backend

# Create .env file
cp .env.example .env

# Edit .env with your settings (especially DB_PASSWORD)
nano .env

# Install dependencies
go mod download

# Run migrations and start server
go run main.go

# Server should start on http://localhost:8080
```

### 5. Serve Frontend

```bash
# Option A: Using Python (simple HTTP server)
cd CodeGeek/frontend
python -m http.server 3000

# Option B: Using Node.js (with live reload)
cd CodeGeek/frontend
npx live-server

# Access at http://localhost:3000 (or your configured port)
```

### 6. Test the Setup

**In Browser:**
1. Navigate to `http://localhost:3000`
2. You should see "CodePlatform" header with "Select a problem" message
3. Open browser DevTools (F12) Console to check for errors

**Backend API Test:**
```bash
curl http://localhost:8080/api/problems
# Should return: {"problems": []}  (empty if no problems in DB)
```

**Judge0 Test:**
```bash
curl http://localhost:2358/submissions?wait=true \
  -H "Content-Type: application/json" \
  -d '{"source_code":"print(\"hello\")","language_id":71}'
```

## 🔧 Configuration

### Backend Configuration (.env file)

```env
# Database
DB_HOST=localhost
DB_PORT=5432
DB_USER=coding_user
DB_PASSWORD=your_password_here
DB_NAME=coding_platform

# Judge0
JUDGE0_URL=http://localhost:2358

# Server
SERVER_PORT=8080
GIN_MODE=debug          # debug or release

# JWT
JWT_SECRET=your-secret-key-change-this
```

### Frontend Configuration (js/api.js)

```javascript
const API_BASE = "http://localhost:8080";  // Change for production
```

## 📊 API Endpoints

### Problems
- `GET /api/problems` - Get all problems
- `GET /api/problems/:id` - Get problem with sample test cases

### Code Execution
- `POST /api/run` - Test code with sample test cases only
- `POST /api/submit` - Submit code (all test cases)

### Authentication
- `POST /api/auth/register` - Create new account
- `POST /api/auth/login` - Login user

## 🗣️ Supported Languages

Judge0 supports 60+ languages. Common ones:

| Language | Judge0 ID |
|----------|-----------|
| Python 3.8.1 | 71 |
| C++ 9.2.0 | 54 |
| C 9.2.0 | 50 |
| Java 13 | 62 |
| JavaScript (Node 12) | 63 |
| Go 1.13.5 | 60 |
| Rust 1.40.0 | 73 |
| C# (Mono) | 51 |
| Ruby 2.7.0 | 72 |
| PHP 7.4.1 | 68 |

## 🌐 Production Deployment (Digital Ocean)

### Initial Droplet Setup

1. **SSH into droplet:**
   ```bash
   ssh root@your_droplet_ip
   ```

2. **Configure cgroups (REQUIRED for Judge0):**
   ```bash
   nano /etc/default/grub
   # Add to GRUB_CMDLINE_LINUX:
   # systemd.unified_cgroup_hierarchy=0 systemd.legacy_systemd_cgroup_controller=yes
   
   update-grub
   reboot
   ```

3. **Install Docker:**
   ```bash
   apt update
   apt install -y docker.io docker-compose
   ```

4. **Setup Judge0:**
   ```bash
   cd /root
   wget https://github.com/judge0/judge0/releases/download/v1.13.1/judge0-v1.13.1.zip
   unzip judge0-v1.13.1.zip
   cd judge0-v1.13.1
   docker-compose up -d
   ```

5. **Install PostgreSQL:**
   ```bash
   apt install -y postgresql postgresql-contrib
   systemctl start postgresql
   
   # Create database
   sudo -u postgres createdb coding_platform
   sudo -u postgres createuser coding_user
   sudo -u postgres psql -c "ALTER USER coding_user WITH PASSWORD 'secure_password';"
   ```

6. **Deploy Backend:**
   ```bash
   cd /root
   git clone your_repo CodeGeek
   cd CodeGeek/backend
   nano .env  # Update credentials
   go run main.go &  # Or use systemd service
   ```

7. **Deploy Frontend (Nginx):**
   ```bash
   apt install -y nginx
   cp -r CodeGeek/frontend/* /var/www/html/
   
   # Configure Nginx to proxy API
   nano /etc/nginx/sites-available/default
   systemctl restart nginx
   ```

### Nginx Configuration Example

```nginx
server {
    listen 80;
    server_name your_domain;

    root /var/www/html;
    index index.html;

    # Serve static files
    location ~ \.(js|css|html|png|jpg|jpeg)$ {
        try_files $uri =404;
    }

    # Proxy API requests
    location /api/ {
        proxy_pass http://localhost:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # API 404 → index.html for SPA routing
    location / {
        try_files $uri /index.html;
    }
}
```

## 🐛 Troubleshooting

### "Cannot GET /api/problems"
- ✅ Check backend is running: `curl http://localhost:8080/api/problems`
- ✅ Check frontend API_BASE is correct in `js/api.js`
- ✅ Check CORS is enabled in main.go

### "Judge0 Internal Error"
- ✅ Check cgroup configuration: `mount | grep cgroup`
- ✅ Check isolate is available: `docker exec judge0-api-1 isolate --version`
- ✅ View Judge0 logs: `docker logs judge0-api-1`

### "Database connection refused"
- ✅ Check PostgreSQL is running: `systemctl status postgresql`
- ✅ Check credentials in .env match database
- ✅ Test connection: `psql -h localhost -U coding_user -d coding_platform`

### Frontend shows "Error loading problems"
- ✅ Open DevTools Console (F12) to see exact error
- ✅ Check backend is accessible: `curl http://localhost:8080`
- ✅ Check backend response format: `curl http://localhost:8080/api/problems`

### Code execution is slow
- ✅ Check Judge0 queue: `curl http://localhost:2358/workers`
- ✅ Check system resources: `docker stats`
- ✅ Reduce code timeout in problem configuration

## 📚 Key Files to Understand

| File | Purpose |
|------|---------|
| `backend/main.go` | Server setup, routes, CORS |
| `backend/config/config.go` | Configuration from .env |
| `backend/services/judge0.go` | Calls Judge0 API, processes results |
| `backend/handlers/submission.go` | Handles /submit and /run endpoints |
| `backend/handlers/problem.go` | Fetches problems from database |
| `frontend/js/main.js` | Loads problems, handles UI |
| `frontend/js/api.js` | Makes API calls to backend |
| `frontend/js/editor.js` | Monaco editor initialization |

## 🔐 Security Considerations

- [ ] Change JWT_SECRET in .env to random value
- [ ] Use HTTPS/SSL in production (Let's Encrypt)
- [ ] Don't expose database credentials in frontend
- [ ] Validate user input on backend
- [ ] Rate limit API endpoints
- [ ] Monitor Judge0 queue for DOS attacks
- [ ] Regularly backup database

## 📖 Additional Resources

- **Judge0 Docs:** https://ce.judge0.com/
- **Judge0 GitHub:** https://github.com/judge0/judge0
- **Go Documentation:** https://golang.org/doc/
- **PostgreSQL Docs:** https://www.postgresql.org/docs/
- **Monaco Editor:** https://microsoft.github.io/monaco-editor/

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is open source and available under the MIT License.

## 💬 Support

- For Judge0 issues: https://discord.com/invite/GRc3v6n
- For Go issues: https://golang.org/help
- For this project: [Create an issue on GitHub]

---

**Happy Coding!** 🚀

