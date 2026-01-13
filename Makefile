# Makefile for DevOps Demo Project

.PHONY: help install test lint security run docker-build docker-run docker-push k8s-deploy k8s-delete clean

# Variables
PYTHON := python
DOCKER_IMAGE := yourusername/devops-api
DOCKER_TAG := latest
K8S_NAMESPACE := default

# Colors
BLUE := \033[0;34m
GREEN := \033[0;32m
RED := \033[0;31m
NC := \033[0m # No Color

help: ## Show this help message
	@echo "$(BLUE)DevOps Demo Project - Available Commands:$(NC)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(GREEN)%-20s$(NC) %s\n", $$1, $$2}'
	@echo ""

install: ## Install Python dependencies
	@echo "$(BLUE)Installing dependencies...$(NC)"
	$(PYTHON) -m pip install --upgrade pip
	pip install -r requirements.txt
	pip install pytest pytest-cov bandit black flake8
	@echo "$(GREEN)✓ Dependencies installed$(NC)"

test: ## Run tests with coverage
	@echo "$(BLUE)Running tests...$(NC)"
	pytest tests/ -v --cov=app --cov-report=term --cov-report=html
	@echo "$(GREEN)✓ Tests completed$(NC)"

test-watch: ## Run tests in watch mode
	@echo "$(BLUE)Running tests in watch mode...$(NC)"
	pytest-watch tests/ -v

lint: ## Run linting
	@echo "$(BLUE)Running linters...$(NC)"
	black --check app/ tests/
	flake8 app/ tests/ --max-line-length=100
	@echo "$(GREEN)✓ Linting completed$(NC)"

format: ## Format code with black
	@echo "$(BLUE)Formatting code...$(NC)"
	black app/ tests/
	@echo "$(GREEN)✓ Code formatted$(NC)"

security: ## Run security scans
	@echo "$(BLUE)Running security scans...$(NC)"
	bandit -r app/ -f txt
	safety check || true
	@echo "$(GREEN)✓ Security scan completed$(NC)"

run: ## Run application locally
	@echo "$(BLUE)Starting application...$(NC)"
	$(PYTHON) -m app.main

dev: ## Run in development mode with auto-reload
	@echo "$(BLUE)Starting in development mode...$(NC)"
	uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

docker-build: ## Build Docker image
	@echo "$(BLUE)Building Docker image...$(NC)"
	docker build -t $(DOCKER_IMAGE):$(DOCKER_TAG) .
	@echo "$(GREEN)✓ Docker image built$(NC)"

docker-run: ## Run Docker container
	@echo "$(BLUE)Running Docker container...$(NC)"
	docker run -d --name devops-api -p 8000:8000 $(DOCKER_IMAGE):$(DOCKER_TAG)
	@echo "$(GREEN)✓ Container running at http://localhost:8000$(NC)"

docker-stop: ## Stop Docker container
	@echo "$(BLUE)Stopping Docker container...$(NC)"
	docker stop devops-api || true
	docker rm devops-api || true
	@echo "$(GREEN)✓ Container stopped$(NC)"

docker-logs: ## View Docker container logs
	docker logs -f devops-api

docker-push: ## Push Docker image to registry
	@echo "$(BLUE)Pushing Docker image...$(NC)"
	docker push $(DOCKER_IMAGE):$(DOCKER_TAG)
	@echo "$(GREEN)✓ Image pushed$(NC)"

docker-compose-up: ## Start services with docker-compose
	@echo "$(BLUE)Starting services with docker-compose...$(NC)"
	docker-compose up -d
	@echo "$(GREEN)✓ Services started$(NC)"
	@echo "  API: http://localhost:8000"
	@echo "  Prometheus: http://localhost:9090"

docker-compose-down: ## Stop services with docker-compose
	@echo "$(BLUE)Stopping services...$(NC)"
	docker-compose down
	@echo "$(GREEN)✓ Services stopped$(NC)"

docker-compose-logs: ## View docker-compose logs
	docker-compose logs -f

k8s-deploy: ## Deploy to Kubernetes
	@echo "$(BLUE)Deploying to Kubernetes...$(NC)"
	kubectl apply -f k8s/ -n $(K8S_NAMESPACE)
	kubectl rollout status deployment/devops-api-deployment -n $(K8S_NAMESPACE)
	@echo "$(GREEN)✓ Deployed to Kubernetes$(NC)"

k8s-delete: ## Delete Kubernetes resources
	@echo "$(BLUE)Deleting Kubernetes resources...$(NC)"
	kubectl delete -f k8s/ -n $(K8S_NAMESPACE) || true
	@echo "$(GREEN)✓ Resources deleted$(NC)"

k8s-status: ## Check Kubernetes deployment status
	@echo "$(BLUE)Kubernetes Status:$(NC)"
	@echo ""
	@echo "Pods:"
	kubectl get pods -l app=devops-api -n $(K8S_NAMESPACE)
	@echo ""
	@echo "Services:"
	kubectl get svc devops-api-service -n $(K8S_NAMESPACE)
	@echo ""
	@echo "HPA:"
	kubectl get hpa devops-api-hpa -n $(K8S_NAMESPACE)

k8s-logs: ## View Kubernetes pod logs
	kubectl logs -l app=devops-api -n $(K8S_NAMESPACE) --tail=100 -f

k8s-describe: ## Describe Kubernetes deployment
	kubectl describe deployment devops-api-deployment -n $(K8S_NAMESPACE)

k8s-scale: ## Scale deployment (usage: make k8s-scale REPLICAS=5)
	@echo "$(BLUE)Scaling deployment to $(REPLICAS) replicas...$(NC)"
	kubectl scale deployment/devops-api-deployment --replicas=$(REPLICAS) -n $(K8S_NAMESPACE)
	@echo "$(GREEN)✓ Scaled to $(REPLICAS) replicas$(NC)"

k8s-restart: ## Restart deployment
	@echo "$(BLUE)Restarting deployment...$(NC)"
	kubectl rollout restart deployment/devops-api-deployment -n $(K8S_NAMESPACE)
	@echo "$(GREEN)✓ Deployment restarted$(NC)"

minikube-start: ## Start Minikube cluster
	@echo "$(BLUE)Starting Minikube...$(NC)"
	minikube start --driver=docker --cpus=2 --memory=4096
	minikube addons enable metrics-server
	@echo "$(GREEN)✓ Minikube started$(NC)"

minikube-stop: ## Stop Minikube cluster
	@echo "$(BLUE)Stopping Minikube...$(NC)"
	minikube stop
	@echo "$(GREEN)✓ Minikube stopped$(NC)"

minikube-url: ## Get Minikube service URL
	@echo "$(BLUE)Service URL:$(NC)"
	@minikube service devops-api-service --url

metrics: ## View Prometheus metrics
	@echo "$(BLUE)Fetching metrics...$(NC)"
	@curl -s http://localhost:8000/metrics | head -20
	@echo ""
	@echo "$(GREEN)Full metrics: http://localhost:8000/metrics$(NC)"

health: ## Check application health
	@echo "$(BLUE)Checking health...$(NC)"
	@curl -s http://localhost:8000/health | jq .
	@echo ""

api-test: ## Test API endpoints
	@echo "$(BLUE)Testing API endpoints...$(NC)"
	@echo ""
	@echo "Health Check:"
	@curl -s http://localhost:8000/health | jq .
	@echo ""
	@echo "Creating item:"
	@curl -s -X POST http://localhost:8000/items \
		-H "Content-Type: application/json" \
		-d '{"name":"Test Item","description":"Test description","price":99.99}' | jq .
	@echo ""
	@echo "Getting items:"
	@curl -s http://localhost:8000/items | jq .
	@echo ""

load-test: ## Run simple load test
	@echo "$(BLUE)Running load test...$(NC)"
	@echo "Sending 100 requests to /health endpoint..."
	@ab -n 100 -c 10 -q http://localhost:8000/health
	@echo "$(GREEN)✓ Load test completed$(NC)"

clean: ## Clean up temporary files
	@echo "$(BLUE)Cleaning up...$(NC)"
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name .pytest_cache -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name htmlcov -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete 2>/dev/null || true
	find . -type f -name ".coverage" -delete 2>/dev/null || true
	@echo "$(GREEN)✓ Cleaned up$(NC)"

setup: install ## Setup development environment
	@echo "$(BLUE)Setting up development environment...$(NC)"
	@echo "Running tests..."
	@make test
	@echo ""
	@echo "$(GREEN)✓ Setup complete!$(NC)"
	@echo ""
	@echo "$(BLUE)Next steps:$(NC)"
	@echo "  1. Run 'make run' to start the application"
	@echo "  2. Run 'make docker-compose-up' to start with Docker"
	@echo "  3. Run 'make k8s-deploy' to deploy to Kubernetes"

all: clean install test security docker-build ## Run all checks and build

ci: install test security ## Run CI checks locally
	@echo "$(GREEN)✓ All CI checks passed$(NC)"

.DEFAULT_GOAL := help
