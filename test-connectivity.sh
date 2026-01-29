#!/bin/bash

# CodeGeek Connectivity Test Script
# Run this to verify all components are working

echo "======================================"
echo "CodeGeek System Connectivity Test"
echo "======================================"
echo ""

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

test_count=0
pass_count=0
fail_count=0

# Function to test connectivity
test_connection() {
  local name=$1
  local url=$2
  test_count=$((test_count + 1))
  
  if curl -s -o /dev/null -w "%{http_code}" "$url" > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} $name"
    pass_count=$((pass_count + 1))
  else
    echo -e "${RED}✗${NC} $name"
    fail_count=$((fail_count + 1))
  fi
}

echo "Testing Backend Connectivity..."
echo "=================================="
test_connection "Backend Server" "http://localhost:8080/api/problems"
test_connection "Backend Health Check" "http://localhost:8080/api"

echo ""
echo "Testing Judge0 Connectivity..."
echo "=================================="
test_connection "Judge0 API Server" "http://localhost:2358/about"
test_connection "Judge0 Languages" "http://localhost:2358/languages"
test_connection "Judge0 Statuses" "http://localhost:2358/statuses"

echo ""
echo "Testing Database Connectivity..."
echo "=================================="

# Check if psql is available
if command -v psql &> /dev/null; then
  if PGPASSWORD="secure_password_123" psql -h localhost -U coding_user -d coding_platform -c "SELECT 1" > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} PostgreSQL Database"
    pass_count=$((pass_count + 1))
    
    # Check if problems exist
    problem_count=$(PGPASSWORD="secure_password_123" psql -h localhost -U coding_user -d coding_platform -t -c "SELECT COUNT(*) FROM problems;" 2>/dev/null || echo "0")
    echo "  └─ Problems in database: $problem_count"
  else
    echo -e "${RED}✗${NC} PostgreSQL Database"
    fail_count=$((fail_count + 1))
  fi
  test_count=$((test_count + 1))
else
  echo -e "${YELLOW}⚠${NC} PostgreSQL client not installed (psql)"
fi

echo ""
echo "Testing Judge0 Submission..."
echo "=================================="

# Test Judge0 with a simple Python submission
response=$(curl -s -X POST http://localhost:2358/submissions?wait=true \
  -H "Content-Type: application/json" \
  -d '{"source_code":"print(\"test\")","language_id":71}' 2>/dev/null)

if echo "$response" | grep -q "stdout"; then
  echo -e "${GREEN}✓${NC} Judge0 Code Execution"
  pass_count=$((pass_count + 1))
else
  echo -e "${RED}✗${NC} Judge0 Code Execution"
  fail_count=$((fail_count + 1))
fi
test_count=$((test_count + 1))

echo ""
echo "======================================"
echo "Test Summary"
echo "======================================"
echo "Total Tests: $test_count"
echo -e "Passed: ${GREEN}$pass_count${NC}"
echo -e "Failed: ${RED}$fail_count${NC}"
echo ""

if [ $fail_count -eq 0 ]; then
  echo -e "${GREEN}✓ All systems operational!${NC}"
  exit 0
else
  echo -e "${RED}✗ Some systems are not responding${NC}"
  echo ""
  echo "Troubleshooting Tips:"
  echo "1. Backend not responding?"
  echo "   - Check if Go server is running: cd backend && go run main.go"
  echo ""
  echo "2. Judge0 not responding?"
  echo "   - Check if running: docker ps | grep judge0"
  echo "   - Check logs: docker logs judge0-api-1"
  echo "   - Restart: cd judge0-v1.13.1 && docker-compose restart"
  echo ""
  echo "3. Database not responding?"
  echo "   - Check PostgreSQL: systemctl status postgresql"
  echo "   - Check credentials in backend/.env match database setup"
  echo ""
  exit 1
fi
