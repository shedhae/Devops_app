#!/bin/bash
# Project Verification Script

set -e

echo "╔════════════════════════════════════════════════════════════╗"
echo "║        DevOps Project - Verification Script               ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Counters
PASS=0
FAIL=0
WARN=0

check_file() {
    if [ -f "$1" ]; then
        echo -e "${GREEN}✓${NC} $1"
        ((PASS++))
    else
        echo -e "${RED}✗${NC} $1 - MISSING"
        ((FAIL++))
    fi
}

check_dir() {
    if [ -d "$1" ]; then
        echo -e "${GREEN}✓${NC} $1/"
        ((PASS++))
    else
        echo -e "${RED}✗${NC} $1/ - MISSING"
        ((FAIL++))
    fi
}

check_command() {
    if command -v $1 &> /dev/null; then
        echo -e "${GREEN}✓${NC} $1 is installed"
        ((PASS++))
    else
        echo -e "${YELLOW}⚠${NC} $1 is not installed"
        ((WARN++))
    fi
}

check_line_count() {
    local file=$1
    local max_lines=$2
    if [ -f "$file" ]; then
        local lines=$(wc -l < "$file")
        if [ $lines -le $max_lines ]; then
            echo -e "${GREEN}✓${NC} $file - $lines lines (≤ $max_lines)"
            ((PASS++))
        else
            echo -e "${RED}✗${NC} $file - $lines lines (> $max_lines)"
            ((FAIL++))
        fi
    else
        echo -e "${RED}✗${NC} $file - NOT FOUND"
        ((FAIL++))
    fi
}

echo -e "${BLUE}[1/8] Checking Project Structure...${NC}"
check_dir "app"
check_dir "tests"
check_dir "k8s"
check_dir ".github/workflows"
check_dir "monitoring"
check_dir "docs"
echo ""

echo -e "${BLUE}[2/8] Checking Application Files...${NC}"
check_file "app/__init__.py"
check_file "app/main.py"
check_line_count "app/main.py" 150
echo ""

echo -e "${BLUE}[3/8] Checking Test Files...${NC}"
check_file "tests/__init__.py"
check_file "tests/test_main.py"
echo ""

echo -e "${BLUE}[4/8] Checking Docker Configuration...${NC}"
check_file "Dockerfile"
check_file "docker-compose.yml"
check_file ".dockerignore"
echo ""

echo -e "${BLUE}[5/8] Checking Kubernetes Manifests...${NC}"
check_file "k8s/deployment.yaml"
check_file "k8s/service.yaml"
check_file "k8s/configmap.yaml"
check_file "k8s/hpa.yaml"
echo ""

echo -e "${BLUE}[6/8] Checking CI/CD Pipelines...${NC}"
check_file ".github/workflows/ci-cd.yml"
check_file ".github/workflows/dast-scan.yml"
check_file ".github/workflows/dependency-check.yml"
echo ""

echo -e "${BLUE}[7/8] Checking Documentation...${NC}"
check_file "README.md"
check_file "docs/FINAL_REPORT.md"
check_file "docs/GITHUB_WORKFLOW.md"
check_file "docs/API_EXAMPLES.md"
check_file "docs/DEPLOYMENT.md"
check_file "SECURITY.md"
check_file "CONTRIBUTING.md"
check_file "CHANGELOG.md"
check_file "LICENSE"
check_file "PROJECT_SUMMARY.md"
echo ""

echo -e "${BLUE}[8/8] Checking Dependencies...${NC}"
check_file "requirements.txt"
check_file ".bandit"
check_file ".zap/rules.tsv"
check_file "monitoring/prometheus.yml"
check_file "Makefile"
check_file "setup.sh"
check_file "setup.ps1"
echo ""

echo -e "${BLUE}Checking Required Tools (Optional)...${NC}"
check_command "python"
check_command "docker"
check_command "kubectl"
check_command "git"
echo ""

# Summary
echo "════════════════════════════════════════════════════════════"
echo -e "${GREEN}PASSED: $PASS${NC}"
if [ $WARN -gt 0 ]; then
    echo -e "${YELLOW}WARNINGS: $WARN${NC}"
fi
if [ $FAIL -gt 0 ]; then
    echo -e "${RED}FAILED: $FAIL${NC}"
fi
echo "════════════════════════════════════════════════════════════"
echo ""

# Final verdict
if [ $FAIL -eq 0 ]; then
    echo -e "${GREEN}✓ Project structure is COMPLETE!${NC}"
    echo ""
    echo "Next steps:"
    echo "  1. Run 'make install' to install dependencies"
    echo "  2. Run 'make test' to run tests"
    echo "  3. Run 'make run' to start the application"
    echo "  4. Check README.md for detailed instructions"
    echo ""
    exit 0
else
    echo -e "${RED}✗ Project structure is INCOMPLETE${NC}"
    echo ""
    echo "Please ensure all required files are present."
    echo ""
    exit 1
fi
