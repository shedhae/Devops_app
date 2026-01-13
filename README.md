# DevOps Demo Project

[![CI/CD Pipeline](https://github.com/yourusername/devops-project/workflows/CI/CD%20Pipeline/badge.svg)](https://github.com/yourusername/devops-project/actions)
[![Security Scan](https://github.com/yourusername/devops-project/workflows/DAST%20Security%20Scan/badge.svg)](https://github.com/yourusername/devops-project/actions)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

A production-ready REST API demonstrating modern DevOps practices including CI/CD, containerization, orchestration, observability, and security scanning.

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Technologies](#technologies)
- [Quick Start](#quick-start)
- [API Documentation](#api-documentation)
- [Docker Usage](#docker-usage)
- [Kubernetes Deployment](#kubernetes-deployment)
- [CI/CD Pipeline](#cicd-pipeline)
- [Observability](#observability)
- [Security](#security)
- [Development](#development)
- [Troubleshooting](#troubleshooting)

---

## 🎯 Overview

This project demonstrates a complete DevOps workflow for a Python FastAPI application:

- **Backend**: FastAPI REST API (< 150 lines)
- **Containerization**: Docker with multi-stage builds
- **Orchestration**: Kubernetes with auto-scaling
- **CI/CD**: GitHub Actions with automated testing and deployment
- **Observability**: Prometheus metrics, structured logging, request tracing
- **Security**: SAST (Bandit, Semgrep), DAST (OWASP ZAP), dependency scanning

**Estimated Setup Time**: 15-20 minutes

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                      GitHub Actions                          │
│  ┌─────────┐  ┌──────────┐  ┌───────┐  ┌─────────────┐    │
│  │  Tests  │→ │ Security │→ │ Build │→ │   Deploy    │    │
│  └─────────┘  └──────────┘  └───────┘  └─────────────┘    │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                    Kubernetes Cluster                        │
│  ┌────────────────────────────────────────────────────┐    │
│  │              Load Balancer Service                  │    │
│  └────────────────────────────────────────────────────┘    │
│                       ↓      ↓      ↓                        │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐             │
│  │  Pod 1   │    │  Pod 2   │    │  Pod 3   │             │
│  │  FastAPI │    │  FastAPI │    │  FastAPI │             │
│  │  :8000   │    │  :8000   │    │  :8000   │             │
│  └──────────┘    └──────────┘    └──────────┘             │
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │        Horizontal Pod Autoscaler (HPA)             │    │
│  │        Min: 2  │  Max: 10  │  Target: 70% CPU      │    │
│  └────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│                      Observability                           │
│  ┌─────────────┐  ┌──────────────┐  ┌─────────────┐       │
│  │ Prometheus  │  │   JSON Logs  │  │  Trace IDs  │       │
│  │  Metrics    │  │  (Structured)│  │  (X-Trace)  │       │
│  └─────────────┘  └──────────────┘  └─────────────┘       │
└─────────────────────────────────────────────────────────────┘
```

### Component Flow

1. **Developer** pushes code to GitHub
2. **GitHub Actions** runs CI/CD pipeline
3. **Tests** execute with coverage reporting
4. **Security scans** (SAST/DAST) check for vulnerabilities
5. **Docker image** built and pushed to Docker Hub
6. **Kubernetes** pulls image and deploys pods
7. **Prometheus** scrapes metrics from pods
8. **Application** serves requests with logging and tracing

---

## 🛠️ Technologies

| Category             | Tool                   | Purpose                    |
| -------------------- | ---------------------- | -------------------------- |
| **Backend**          | Python 3.11, FastAPI   | REST API framework         |
| **Testing**          | Pytest                 | Unit and integration tests |
| **Containerization** | Docker, Docker Compose | Container runtime          |
| **Orchestration**    | Kubernetes, Minikube   | Container orchestration    |
| **CI/CD**            | GitHub Actions         | Automation pipeline        |
| **Security (SAST)**  | Bandit, Semgrep        | Static code analysis       |
| **Security (DAST)**  | OWASP ZAP              | Dynamic security testing   |
| **Metrics**          | Prometheus             | Metrics collection         |
| **Logging**          | Python logging (JSON)  | Structured logs            |
| **Tracing**          | Custom middleware      | Request correlation        |

---

## 🚀 Quick Start

### Prerequisites

- Python 3.11+
- Docker & Docker Compose
- kubectl
- Minikube or Kind (for local K8s)
- Git

### Local Development

```bash
# 1. Clone repository
git clone https://github.com/yourusername/devops-project.git
cd devops-project

# 2. Create virtual environment
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# 3. Install dependencies
pip install -r requirements.txt

# 4. Run application
python -m app.main

# 5. Test endpoints
curl http://localhost:8000/health
```

### Run Tests

```bash
# Run all tests with coverage
pytest tests/ -v --cov=app --cov-report=term

# Run specific test
pytest tests/test_main.py::test_health_check -v
```

---

## 📡 API Documentation

### Endpoints

#### 1. Health Check

```http
GET /health
```

**Response:**

```json
{
  "status": "healthy",
  "timestamp": "2026-01-12T10:30:00.123456"
}
```

#### 2. Get All Items

```http
GET /items
```

**Response:**

```json
[
  {
    "id": "123e4567-e89b-12d3-a456-426614174000",
    "name": "Laptop",
    "description": "High-performance laptop",
    "price": 999.99
  }
]
```

#### 3. Create Item

```http
POST /items
Content-Type: application/json

{
  "name": "Laptop",
  "description": "High-performance laptop",
  "price": 999.99
}
```

**Response:** (201 Created)

```json
{
  "id": "123e4567-e89b-12d3-a456-426614174000",
  "name": "Laptop",
  "description": "High-performance laptop",
  "price": 999.99
}
```

**Validation Errors:** (422 Unprocessable Entity)

```json
{
  "detail": [
    {
      "loc": ["body", "price"],
      "msg": "ensure this value is greater than 0",
      "type": "value_error.number.not_gt"
    }
  ]
}
```

#### 4. Prometheus Metrics

```http
GET /metrics
```

**Response:** (Prometheus format)

```
# HELP api_requests_total Total API requests
# TYPE api_requests_total counter
api_requests_total{endpoint="/health",method="GET",status="200"} 42.0

# HELP api_request_duration_seconds Request duration
# TYPE api_request_duration_seconds histogram
api_request_duration_seconds_bucket{endpoint="/items",method="GET",le="0.005"} 10.0
```

### Using cURL

```bash
# Health check
curl http://localhost:8000/health

# Get items
curl http://localhost:8000/items

# Create item
curl -X POST http://localhost:8000/items \
  -H "Content-Type: application/json" \
  -d '{"name":"Laptop","description":"Gaming laptop","price":1299.99}'

# View metrics
curl http://localhost:8000/metrics
```

### Using Python

```python
import requests

# Create item
response = requests.post(
    "http://localhost:8000/items",
    json={
        "name": "Laptop",
        "description": "Gaming laptop",
        "price": 1299.99
    }
)
print(response.json())
```

---

## 🐳 Docker Usage

### Build Image

```bash
# Build Docker image
docker build -t devops-api:latest .

# Check image size
docker images devops-api:latest
```

### Run Container

```bash
# Run single container
docker run -d -p 8000:8000 --name api devops-api:latest

# View logs
docker logs -f api

# Stop container
docker stop api
docker rm api
```

### Docker Compose

```bash
# Start all services (API + Prometheus)
docker-compose up -d

# View logs
docker-compose logs -f

# Check status
docker-compose ps

# Stop services
docker-compose down
```

**Access Services:**

- API: http://localhost:8000
- Prometheus: http://localhost:9090

### Docker Best Practices Used

1. **Multi-stage builds**: Reduces image size (450MB → 180MB)
2. **Non-root user**: Security hardening (UID 1000)
3. **Minimal base image**: `python:3.11-slim`
4. **Health checks**: Container orchestration support
5. **Layer caching**: Faster rebuilds

---

## ☸️ Kubernetes Deployment

### Setup Minikube

```bash
# Start Minikube
minikube start --driver=docker

# Enable metrics server (for HPA)
minikube addons enable metrics-server

# Verify cluster
kubectl cluster-info
```

### Deploy Application

```bash
# Apply all manifests
kubectl apply -f k8s/

# Or apply individually
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/hpa.yaml

# Check deployment status
kubectl rollout status deployment/devops-api-deployment

# View pods
kubectl get pods -l app=devops-api

# View service
kubectl get svc devops-api-service
```

### Access Application

```bash
# Get Minikube IP
minikube ip

# Get service URL
minikube service devops-api-service --url

# Access API
curl $(minikube service devops-api-service --url)/health
```

### Monitor Resources

```bash
# View pod logs
kubectl logs -l app=devops-api --tail=50 -f

# Describe pod
kubectl describe pod <pod-name>

# Check HPA status
kubectl get hpa devops-api-hpa

# View events
kubectl get events --sort-by='.lastTimestamp'
```

### Scaling

```bash
# Manual scaling
kubectl scale deployment devops-api-deployment --replicas=5

# Check HPA (auto-scaling)
kubectl get hpa -w

# Load testing (generates load for auto-scaling)
kubectl run -it --rm load-generator --image=busybox /bin/sh
# Inside pod:
while true; do wget -q -O- http://devops-api-service/health; done
```

### Cleanup

```bash
# Delete all resources
kubectl delete -f k8s/

# Stop Minikube
minikube stop

# Delete Minikube cluster
minikube delete
```

### Kubernetes Components Explained

**Deployment:**

- Manages 3 replica pods
- Rolling update strategy
- Resource limits: 256Mi RAM, 500m CPU
- Health probes every 10s

**Service:**

- Type: LoadBalancer
- Exposes port 80 → container port 8000
- NodePort: 30080 (for Minikube)

**ConfigMap:**

- Environment variables
- Non-sensitive configuration

**HPA:**

- Min replicas: 2
- Max replicas: 10
- Target CPU: 70%
- Target Memory: 80%

---

## 🔄 CI/CD Pipeline

### Pipeline Stages

The GitHub Actions pipeline consists of 4 main jobs:

```
┌──────────┐     ┌──────────────┐     ┌───────┐     ┌────────┐
│   Test   │────→│   Security   │────→│ Build │────→│ Deploy │
└──────────┘     └──────────────┘     └───────┘     └────────┘
   ↓                    ↓                  ↓            ↓
 Pytest             Bandit             Docker        kubectl
 Coverage           Semgrep            Push Hub      apply
```

### Job Details

**1. Test Job**

- Installs Python dependencies
- Runs pytest with coverage (target: >80%)
- Uploads coverage to Codecov
- Caches pip dependencies

**2. Security Scan Job**

- Runs Bandit (Python SAST)
- Runs Semgrep (pattern-based)
- Generates security reports
- Uploads artifacts

**3. Build Job**

- Builds Docker image
- Tags with branch and SHA
- Pushes to Docker Hub
- Uses BuildKit cache

**4. Deploy Job**

- Deploys to Kubernetes
- Performs health checks
- Runs smoke tests
- Only on `main` branch

### Triggers

- **Push**: All branches
- **Pull Request**: To `main` and `develop`
- **Schedule**: DAST scans daily at 2 AM

### Required Secrets

Configure in GitHub Settings → Secrets:

```yaml
DOCKER_USERNAME: your-dockerhub-username
DOCKER_PASSWORD: your-dockerhub-token
KUBE_CONFIG: base64-encoded kubeconfig
```

### Generate KUBE_CONFIG

```bash
# Encode kubeconfig
cat ~/.kube/config | base64 -w 0

# Add to GitHub secrets
```

### Manual Workflow Trigger

```bash
# Trigger from GitHub UI: Actions → CI/CD Pipeline → Run workflow

# Or using gh CLI
gh workflow run ci-cd.yml
```

---

## 📊 Observability

### Metrics

**Prometheus Metrics Exposed:**

1. **api_requests_total** (Counter)

   - Labels: method, endpoint, status
   - Purpose: Track request volume

2. **api_request_duration_seconds** (Histogram)
   - Labels: method, endpoint
   - Purpose: Measure latency

**View Metrics:**

```bash
# Raw metrics
curl http://localhost:8000/metrics

# Prometheus UI (with docker-compose)
open http://localhost:9090
```

**Example Prometheus Queries:**

```promql
# Request rate (per second)
rate(api_requests_total[5m])

# Average latency
histogram_quantile(0.95, rate(api_request_duration_seconds_bucket[5m]))

# Error rate
sum(rate(api_requests_total{status=~"5.."}[5m])) / sum(rate(api_requests_total[5m]))
```

### Logging

**Structured JSON Logs:**

```json
{
  "timestamp": "2026-01-12T10:30:00.123456",
  "trace_id": "abc123-def456-789",
  "event": "request_completed",
  "method": "POST",
  "path": "/items",
  "status": 201,
  "duration_seconds": 0.0234
}
```

**View Logs:**

```bash
# Local
python -m app.main 2>&1 | jq .

# Docker
docker-compose logs -f api | jq .

# Kubernetes
kubectl logs -l app=devops-api -f | jq .
```

### Tracing

**Correlation IDs:**

Every request gets a unique trace ID in the response header:

```http
X-Trace-ID: abc123-def456-789
```

Use this ID to correlate logs across microservices.

---

## 🔒 Security

### SAST (Static Application Security Testing)

**Bandit** - Python security linter

```bash
# Run Bandit locally
pip install bandit
bandit -r app/ -f txt

# Common checks:
# - Hard-coded passwords
# - SQL injection
# - Shell injection
# - Unsafe deserialization
```

**Semgrep** - Pattern-based scanning

```bash
# Run Semgrep locally
pip install semgrep
semgrep --config auto app/

# Checks for:
# - OWASP Top 10
# - Common vulnerabilities
# - Code quality issues
```

### DAST (Dynamic Application Security Testing)

**OWASP ZAP** - Web application scanner

```bash
# Run ZAP baseline scan
docker run -t owasp/zap2docker-stable zap-baseline.py \
  -t http://localhost:8000 -r zap-report.html

# Checks for:
# - XSS vulnerabilities
# - SQL injection
# - Security headers
# - SSL/TLS issues
```

### Dependency Scanning

```bash
# Check for vulnerable dependencies
pip install safety
safety check

# Update dependencies
pip-review --auto
```

### Security Best Practices Implemented

✅ Non-root Docker user  
✅ Input validation (Pydantic)  
✅ No hardcoded secrets  
✅ HTTPS ready  
✅ Security headers (planned)  
✅ Rate limiting (planned)  
✅ Regular dependency updates  
✅ Automated security scanning

---

## 💻 Development

### Project Structure

```
devops-project/
├── .github/
│   └── workflows/
│       ├── ci-cd.yml           # Main CI/CD pipeline
│       ├── dast-scan.yml       # Security scanning
│       └── dependency-check.yml # Dependency updates
├── app/
│   ├── __init__.py
│   └── main.py                 # FastAPI application (148 lines)
├── tests/
│   ├── __init__.py
│   └── test_main.py           # Test suite
├── k8s/
│   ├── deployment.yaml        # K8s Deployment
│   ├── service.yaml           # K8s Service
│   ├── configmap.yaml         # Configuration
│   └── hpa.yaml               # Auto-scaling
├── monitoring/
│   └── prometheus.yml         # Prometheus config
├── docs/
│   ├── GITHUB_WORKFLOW.md     # Issue/PR examples
│   └── FINAL_REPORT.md        # Project report
├── Dockerfile                 # Container definition
├── docker-compose.yml         # Local orchestration
├── requirements.txt           # Python dependencies
├── .bandit                    # Bandit config
├── .gitignore                 # Git ignore rules
├── SECURITY.md                # Security policy
└── README.md                  # This file
```

### Adding New Features

1. Create GitHub issue
2. Create feature branch: `git checkout -b feature/my-feature`
3. Implement changes
4. Add tests
5. Run tests locally: `pytest tests/ -v`
6. Commit: `git commit -m "feat: add new feature"`
7. Push: `git push origin feature/my-feature`
8. Create Pull Request
9. Wait for CI/CD to pass
10. Request review
11. Merge after approval

### Commit Message Convention

```
feat: Add new feature
fix: Bug fix
docs: Documentation update
test: Add tests
refactor: Code refactoring
chore: Maintenance tasks
```

---

## 🔧 Troubleshooting

### Common Issues

**1. Port Already in Use**

```bash
# Find process using port 8000
lsof -i :8000  # Mac/Linux
netstat -ano | findstr :8000  # Windows

# Kill process
kill -9 <PID>
```

**2. Docker Build Fails**

```bash
# Clear Docker cache
docker system prune -a

# Rebuild without cache
docker build --no-cache -t devops-api:latest .
```

**3. Kubernetes Pods Not Starting**

```bash
# Check pod status
kubectl get pods -l app=devops-api

# View pod logs
kubectl logs <pod-name>

# Describe pod for events
kubectl describe pod <pod-name>

# Common fixes:
# - Check image pull policy
# - Verify image exists
# - Check resource limits
```

**4. Tests Failing**

```bash
# Run with verbose output
pytest tests/ -vv

# Run specific test
pytest tests/test_main.py::test_health_check -vv

# Clear pytest cache
pytest --cache-clear
```

**5. Metrics Not Showing**

```bash
# Check metrics endpoint
curl http://localhost:8000/metrics

# Verify Prometheus config
docker-compose exec prometheus cat /etc/prometheus/prometheus.yml

# Check Prometheus targets
open http://localhost:9090/targets
```

### Getting Help

- **Issues**: https://github.com/yourusername/devops-project/issues
- **Discussions**: https://github.com/yourusername/devops-project/discussions
- **Security**: security@example.com

---

## 📚 Additional Resources

- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Prometheus Documentation](https://prometheus.io/docs/)
- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 👥 Contributors

- Your Name (@yourusername) - Initial work

---

## 🙏 Acknowledgments

- FastAPI community
- Kubernetes community
- DevOps best practices from Cloud Native Computing Foundation (CNCF)
- Security guidelines from OWASP

---

**Made with ❤️ for learning DevOps**
