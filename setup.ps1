# Setup script for local development (Windows)

Write-Host "🚀 Setting up DevOps Demo Project..." -ForegroundColor Green

# Check Python version
Write-Host "📋 Checking Python version..." -ForegroundColor Cyan
try {
    $pythonVersion = python --version
    Write-Host "✅ $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Python is not installed. Please install Python 3.11+" -ForegroundColor Red
    exit 1
}

# Create virtual environment
Write-Host "📦 Creating virtual environment..." -ForegroundColor Cyan
python -m venv venv

# Activate virtual environment
Write-Host "🔄 Activating virtual environment..." -ForegroundColor Cyan
.\venv\Scripts\Activate.ps1

# Upgrade pip
Write-Host "⬆️ Upgrading pip..." -ForegroundColor Cyan
python -m pip install --upgrade pip

# Install dependencies
Write-Host "📥 Installing dependencies..." -ForegroundColor Cyan
pip install -r requirements.txt

# Install development dependencies
Write-Host "🛠️ Installing development dependencies..." -ForegroundColor Cyan
pip install pytest pytest-cov bandit black flake8 safety

# Run tests
Write-Host "🧪 Running tests..." -ForegroundColor Cyan
pytest tests/ -v --cov=app --cov-report=term

# Run security scan
Write-Host "🔒 Running security scan..." -ForegroundColor Cyan
bandit -r app/ -f txt

# Check for vulnerabilities
Write-Host "🔍 Checking dependencies for vulnerabilities..." -ForegroundColor Cyan
try {
    safety check
} catch {
    Write-Host "⚠️ Some dependencies may have known vulnerabilities" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "✅ Setup complete!" -ForegroundColor Green
Write-Host ""
Write-Host "To start the application:" -ForegroundColor Cyan
Write-Host "  python -m app.main"
Write-Host ""
Write-Host "To run tests:" -ForegroundColor Cyan
Write-Host "  pytest tests/ -v"
Write-Host ""
Write-Host "To start with Docker:" -ForegroundColor Cyan
Write-Host "  docker-compose up -d"
Write-Host ""
Write-Host "Happy coding! 🎉" -ForegroundColor Green
