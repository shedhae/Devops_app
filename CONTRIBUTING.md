# Contributing to DevOps Demo Project

Thank you for your interest in contributing! This document provides guidelines for contributing to the project.

## Code of Conduct

Be respectful, inclusive, and professional in all interactions.

## How to Contribute

### Reporting Bugs

1. Check if the bug has already been reported in [Issues](https://github.com/yourusername/devops-project/issues)
2. Create a new issue with:
   - Clear title
   - Steps to reproduce
   - Expected vs actual behavior
   - Environment details (OS, Python version, etc.)
   - Logs or screenshots

### Suggesting Features

1. Open an issue with the `enhancement` label
2. Describe the feature and its use case
3. Explain why it would be valuable

### Pull Request Process

1. **Fork the repository**

   ```bash
   git clone https://github.com/yourusername/devops-project.git
   cd devops-project
   ```

2. **Create a feature branch**

   ```bash
   git checkout -b feature/your-feature-name
   ```

3. **Make your changes**

   - Follow the code style (PEP 8 for Python)
   - Add tests for new features
   - Update documentation

4. **Run tests locally**

   ```bash
   pytest tests/ -v --cov=app
   ```

5. **Commit your changes**

   ```bash
   git commit -m "feat: add new feature"
   ```

   Use conventional commit messages:

   - `feat:` - New feature
   - `fix:` - Bug fix
   - `docs:` - Documentation changes
   - `test:` - Adding tests
   - `refactor:` - Code refactoring
   - `chore:` - Maintenance tasks

6. **Push to your fork**

   ```bash
   git push origin feature/your-feature-name
   ```

7. **Open a Pull Request**
   - Provide clear description
   - Link related issues
   - Ensure CI/CD passes

### Code Review

- PRs require at least 2 approvals
- Address all review comments
- Keep discussions professional and constructive
- Update PR based on feedback

## Development Setup

```bash
# Clone repository
git clone https://github.com/yourusername/devops-project.git
cd devops-project

# Create virtual environment
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Install dev dependencies
pip install pytest pytest-cov bandit black flake8

# Run tests
pytest tests/ -v

# Run security scan
bandit -r app/

# Format code
black app/ tests/
```

## Coding Standards

### Python

- Follow PEP 8 style guide
- Use type hints
- Add docstrings to functions
- Maximum line length: 100 characters
- Use `black` for formatting

### Testing

- Write tests for all new features
- Maintain >80% code coverage
- Use descriptive test names
- Follow AAA pattern (Arrange, Act, Assert)

### Documentation

- Update README.md for user-facing changes
- Add docstrings to new functions
- Update API documentation
- Include examples where helpful

## Project Structure

```
devops-project/
├── app/              # Application code
├── tests/            # Test files
├── k8s/              # Kubernetes manifests
├── .github/          # GitHub Actions workflows
├── docs/             # Documentation
└── monitoring/       # Observability configs
```

## Questions?

Feel free to open an issue with the `question` label or reach out to maintainers.

Thank you for contributing! 🎉
