# 🚀 CodeGeek Deployment Checklist

Use this checklist before deploying to production on your Digital Ocean droplet.

## Pre-Deployment (Local Testing)

### Code Quality
- [ ] No uncommitted changes: `git status`
- [ ] No console errors in browser (F12 DevTools)
- [ ] No Go build errors: `go build`
- [ ] Frontend loads without 404 errors
- [ ] API calls have correct endpoints

### Local Testing
- [ ] Backend runs: `go run main.go`
- [ ] Judge0 running: `docker ps | grep judge0`
- [ ] Database accessible: `psql -U coding_user -d coding_platform`
- [ ] Frontend connects to backend (check Console)
- [ ] Can fetch and display problems
- [ ] Can run code with sample test cases
- [ ] Can submit code against all test cases
- [ ] Language selection changes Monaco language
- [ ] Editor syntax highlighting works

### Configuration
- [ ] `.env` file created with all required variables
- [ ] `JWT_SECRET` changed from default
- [ ] Database credentials are correct
- [ ] Judge0 URL is correct (`http://localhost:2358`)
- [ ] Ports don't conflict with existing services

---

## Droplet Deployment

### Initial Setup (One-time)

**On Digital Ocean Console or Terminal:**

```bash
ssh root@your_droplet_ip
```

- [ ] **Cgroup Setup** (CRITICAL for Judge0)
  ```bash
  nano /etc/default/grub
  # Add to GRUB_CMDLINE_LINUX: 
  # systemd.unified_cgroup_hierarchy=0 systemd.legacy_systemd_cgroup_controller=yes
  
  update-grub
  reboot
  ```

- [ ] Verify cgroups after reboot: `mount | grep cgroup`

- [ ] **Install Docker & Docker Compose**
  ```bash
  apt update
  apt install -y docker.io docker-compose
  docker --version
  docker-compose --version
  ```

- [ ] **Setup Judge0**
  ```bash
  cd /root
  wget https://github.com/judge0/judge0/releases/download/v1.13.1/judge0-v1.13.1.zip
  unzip judge0-v1.13.1.zip
  cd judge0-v1.13.1
  docker-compose up -d
  sleep 30
  curl http://localhost:2358/about
  ```

- [ ] **Install Go**
  ```bash
  wget https://dl.google.com/go/go1.21.0.linux-amd64.tar.gz
  tar -C /usr/local -xzf go1.21.0.linux-amd64.tar.gz
  export PATH=$PATH:/usr/local/go/bin
  go version
  ```

- [ ] **Setup PostgreSQL**
  ```bash
  apt install -y postgresql postgresql-contrib
  systemctl start postgresql
  systemctl enable postgresql
  
  # Create DB and user
  sudo -u postgres createdb coding_platform
  sudo -u postgres createuser coding_user
  sudo -u postgres psql -c "ALTER USER coding_user WITH PASSWORD 'your_secure_password';"
  ```

### Application Deployment

- [ ] **Clone Repository**
  ```bash
  cd /root
  git clone your_repo CodeGeek
  cd CodeGeek
  ```

- [ ] **Setup Backend**
  ```bash
  cd backend
  cp .env.example .env
  nano .env  # Update credentials
  go mod download
  go build -o coding-platform
  ```

- [ ] **Test Backend Locally**
  ```bash
  ./coding-platform &
  sleep 5
  curl http://localhost:8080/api/problems
  kill %1
  ```

- [ ] **Setup Nginx**
  ```bash
  apt install -y nginx
  cp /root/CodeGeek/frontend/* /var/www/html/
  nano /etc/nginx/sites-available/default  # Add proxy config
  systemctl restart nginx
  ```

- [ ] **Configure Firewall**
  ```bash
  ufw allow 22/tcp
  ufw allow 80/tcp
  ufw allow 443/tcp
  ufw enable
  ```

- [ ] **Create Systemd Service (Backend)**
  ```bash
  sudo nano /etc/systemd/system/coding-platform.service
  ```
  
  **Add:**
  ```ini
  [Unit]
  Description=CodeGeek Backend
  After=network.target

  [Service]
  Type=simple
  User=root
  WorkingDirectory=/root/CodeGeek/backend
  ExecStart=/root/CodeGeek/backend/coding-platform
  Restart=always
  RestartSec=10

  [Install]
  WantedBy=multi-user.target
  ```

  ```bash
  systemctl daemon-reload
  systemctl enable coding-platform
  systemctl start coding-platform
  ```

- [ ] **Check Service Status**
  ```bash
  systemctl status coding-platform
  systemctl status nginx
  systemctl status postgresql
  docker ps | grep judge0
  ```

---

## Post-Deployment Testing

### Connectivity Tests
- [ ] Run: `bash test-connectivity.sh` (or `powershell -ExecutionPolicy Bypass -File test-connectivity.ps1`)
- [ ] All tests pass (6/6 or higher)

### Frontend Testing
- [ ] Access: `http://your_droplet_ip`
- [ ] Problems load in sidebar
- [ ] Clicking problem shows description
- [ ] Language dropdown works
- [ ] Run button executes code
- [ ] Submit button tests all cases
- [ ] Results display correctly
- [ ] No 404 errors in DevTools Network tab

### Backend Testing
```bash
# Get all problems
curl http://your_droplet_ip:8080/api/problems

# Get single problem
curl http://your_droplet_ip:8080/api/problems/1

# Test code run
curl -X POST http://your_droplet_ip:8080/api/run \
  -H "Content-Type: application/json" \
  -d '{
    "problem_id": 1,
    "language_id": 71,
    "source_code": "print(\"hello\")"
  }'
```

### Judge0 Testing
```bash
curl http://localhost:2358/workers
curl http://localhost:2358/config_info
```

---

## Production Optimization

- [ ] Set `GIN_MODE=release` in `.env`
- [ ] Enable HTTPS with Let's Encrypt
  ```bash
  apt install -y certbot python3-certbot-nginx
  certbot --nginx -d your_domain
  ```

- [ ] Setup SSL/TLS renewal
  ```bash
  systemctl enable certbot.timer
  systemctl start certbot.timer
  ```

- [ ] Backup database regularly
  ```bash
  # Create backup
  pg_dump -U coding_user -d coding_platform > backup_$(date +%Y%m%d_%H%M%S).sql
  ```

- [ ] Monitor logs
  ```bash
  # Backend logs
  journalctl -u coding-platform -f
  
  # Nginx logs
  tail -f /var/log/nginx/error.log
  
  # Judge0 logs
  docker logs judge0-api-1 -f
  ```

- [ ] Setup monitoring (optional)
  - New Relic
  - DataDog
  - Prometheus + Grafana

---

## Troubleshooting During Deployment

### Service Won't Start
```bash
# Check logs
systemctl status coding-platform
journalctl -u coding-platform -n 50

# Manual test
cd /root/CodeGeek/backend
./coding-platform

# Check port is free
netstat -tlnp | grep 8080
```

### Judge0 Not Working
```bash
# Check container
docker ps | grep judge0
docker logs judge0-api-1

# Restart
cd /root/judge0-v1.13.1
docker-compose restart

# Check cgroups
mount | grep cgroup
cat /proc/cgroups
```

### Database Connection Error
```bash
# Test connection
PGPASSWORD="your_password" psql -h localhost -U coding_user -d coding_platform -c "SELECT 1;"

# Check PostgreSQL
systemctl status postgresql
ps aux | grep postgres

# Check .env credentials
cat backend/.env | grep DB_
```

### Frontend API Errors
```bash
# Check Nginx proxy config
cat /etc/nginx/sites-available/default

# Check backend is running
curl http://localhost:8080/api/problems

# Check CORS headers
curl -I http://your_droplet_ip:8080/api/problems
```

---

## Maintenance

### Weekly
- [ ] Check disk space: `df -h`
- [ ] Check memory: `free -h`
- [ ] Review logs for errors

### Monthly
- [ ] Backup database
- [ ] Update system: `apt update && apt upgrade`
- [ ] Check certificate renewal: `certbot renew --dry-run`

### Quarterly
- [ ] Update Go: `go version`
- [ ] Update Judge0: Check GitHub releases
- [ ] Review security settings

---

## Rollback Plan

If something goes wrong:

1. **Database Rollback**
   ```bash
   # Stop service
   systemctl stop coding-platform
   
   # Restore backup
   psql -U coding_user -d coding_platform < backup_20240101_120000.sql
   
   # Restart
   systemctl start coding-platform
   ```

2. **Code Rollback**
   ```bash
   cd /root/CodeGeek
   git log --oneline
   git revert commit_hash
   cd backend && go build -o coding-platform
   systemctl restart coding-platform
   ```

3. **Judge0 Rollback**
   ```bash
   cd /root/judge0-v1.13.1
   docker-compose down
   cd ..
   rm -rf judge0-v1.13.1
   # Re-download and setup from JUDGE0_SETUP_GUIDE.md
   ```

---

## Support Resources

- **Issues?** Check `JUDGE0_SETUP_GUIDE.md` → Troubleshooting section
- **Backend?** Check `README.md` → API Endpoints section
- **Judge0?** Visit https://discord.com/invite/GRc3v6n
- **Database?** Visit https://www.postgresql.org/docs/

---

**Status:** Ready for deployment ✅

**Last Updated:** January 29, 2026
