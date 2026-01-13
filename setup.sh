#!/bin/bash
# Setup script for local development

set -e

echo "🚀 Setting up DevOps Demo Project..."

# Check Python version
echo "📋 Checking Python version..."
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 is not installed. Please install Python 3.11+"
    exit 1
fi

PYTHON_VERSION=$(python3 --version | cut -d' ' -f2 | cut -d'.' -f1,2)
echo "✅ Python version: $PYTHON_VERSION"

# Create virtual environment
echo "📦 Creating virtual environment..."
python3 -m venv venv

# Activate virtual environment
echo "🔄 Activating virtual environment..."
if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "win32" ]]; then
    source venv/Scripts/activate
else
    source venv/bin/activate
fi

# Install dependencies
echo "📥 Installing dependencies..."
pip install --upgrade pip
pip install -r requirements.txt

# Install development dependencies
echo "🛠️ Installing development dependencies..."
pip install pytest pytest-cov bandit black flake8 safety

# Run tests
echo "🧪 Running tests..."
pytest tests/ -v --cov=app --cov-report=term

# Run security scan
echo "🔒 Running security scan..."
bandit -r app/ -f txt

# Check for vulnerabilities
echo "🔍 Checking dependencies for vulnerabilities..."
safety check || echo "⚠️ Some dependencies may have known vulnerabilities"

echo ""
echo "✅ Setup complete!"
echo ""
echo "To start the application:"
echo "  python -m app.main"
echo ""
echo "To run tests:"
echo "  pytest tests/ -v"
echo ""
echo "To start with Docker:"
echo "  docker-compose up -d"
echo ""
echo "Happy coding! 🎉"
