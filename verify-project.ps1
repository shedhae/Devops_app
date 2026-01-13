# PowerShell Project Verification Script

Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║        DevOps Project - Verification Script               ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Counters
$PASS = 0
$FAIL = 0
$WARN = 0

function Check-File {
    param($path)
    if (Test-Path $path) {
        Write-Host "✓ $path" -ForegroundColor Green
        $script:PASS++
    } else {
        Write-Host "✗ $path - MISSING" -ForegroundColor Red
        $script:FAIL++
    }
}

function Check-Dir {
    param($path)
    if (Test-Path $path -PathType Container) {
        Write-Host "✓ $path/" -ForegroundColor Green
        $script:PASS++
    } else {
        Write-Host "✗ $path/ - MISSING" -ForegroundColor Red
        $script:FAIL++
    }
}

function Check-Command {
    param($cmd)
    if (Get-Command $cmd -ErrorAction SilentlyContinue) {
        Write-Host "✓ $cmd is installed" -ForegroundColor Green
        $script:PASS++
    } else {
        Write-Host "⚠ $cmd is not installed" -ForegroundColor Yellow
        $script:WARN++
    }
}

function Check-LineCount {
    param($file, $maxLines)
    if (Test-Path $file) {
        $lines = (Get-Content $file | Measure-Object -Line).Lines
        if ($lines -le $maxLines) {
            Write-Host "✓ $file - $lines lines (≤ $maxLines)" -ForegroundColor Green
            $script:PASS++
        } else {
            Write-Host "✗ $file - $lines lines (> $maxLines)" -ForegroundColor Red
            $script:FAIL++
        }
    } else {
        Write-Host "✗ $file - NOT FOUND" -ForegroundColor Red
        $script:FAIL++
    }
}

Write-Host "[1/8] Checking Project Structure..." -ForegroundColor Blue
Check-Dir "app"
Check-Dir "tests"
Check-Dir "k8s"
Check-Dir ".github/workflows"
Check-Dir "monitoring"
Check-Dir "docs"
Write-Host ""

Write-Host "[2/8] Checking Application Files..." -ForegroundColor Blue
Check-File "app/__init__.py"
Check-File "app/main.py"
Check-LineCount "app/main.py" 150
Write-Host ""

Write-Host "[3/8] Checking Test Files..." -ForegroundColor Blue
Check-File "tests/__init__.py"
Check-File "tests/test_main.py"
Write-Host ""

Write-Host "[4/8] Checking Docker Configuration..." -ForegroundColor Blue
Check-File "Dockerfile"
Check-File "docker-compose.yml"
Check-File ".dockerignore"
Write-Host ""

Write-Host "[5/8] Checking Kubernetes Manifests..." -ForegroundColor Blue
Check-File "k8s/deployment.yaml"
Check-File "k8s/service.yaml"
Check-File "k8s/configmap.yaml"
Check-File "k8s/hpa.yaml"
Write-Host ""

Write-Host "[6/8] Checking CI/CD Pipelines..." -ForegroundColor Blue
Check-File ".github/workflows/ci-cd.yml"
Check-File ".github/workflows/dast-scan.yml"
Check-File ".github/workflows/dependency-check.yml"
Write-Host ""

Write-Host "[7/8] Checking Documentation..." -ForegroundColor Blue
Check-File "README.md"
Check-File "docs/FINAL_REPORT.md"
Check-File "docs/GITHUB_WORKFLOW.md"
Check-File "docs/API_EXAMPLES.md"
Check-File "docs/DEPLOYMENT.md"
Check-File "SECURITY.md"
Check-File "CONTRIBUTING.md"
Check-File "CHANGELOG.md"
Check-File "LICENSE"
Check-File "PROJECT_SUMMARY.md"
Write-Host ""

Write-Host "[8/8] Checking Dependencies..." -ForegroundColor Blue
Check-File "requirements.txt"
Check-File ".bandit"
Check-File ".zap/rules.tsv"
Check-File "monitoring/prometheus.yml"
Check-File "Makefile"
Check-File "setup.sh"
Check-File "setup.ps1"
Write-Host ""

Write-Host "Checking Required Tools (Optional)..." -ForegroundColor Blue
Check-Command "python"
Check-Command "docker"
Check-Command "kubectl"
Check-Command "git"
Write-Host ""

# Summary
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "PASSED: $PASS" -ForegroundColor Green
if ($WARN -gt 0) {
    Write-Host "WARNINGS: $WARN" -ForegroundColor Yellow
}
if ($FAIL -gt 0) {
    Write-Host "FAILED: $FAIL" -ForegroundColor Red
}
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

# Final verdict
if ($FAIL -eq 0) {
    Write-Host "✓ Project structure is COMPLETE!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Cyan
    Write-Host "  1. Run 'make install' to install dependencies"
    Write-Host "  2. Run 'make test' to run tests"
    Write-Host "  3. Run 'make run' to start the application"
    Write-Host "  4. Check README.md for detailed instructions"
    Write-Host ""
    exit 0
} else {
    Write-Host "✗ Project structure is INCOMPLETE" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please ensure all required files are present."
    Write-Host ""
    exit 1
}
