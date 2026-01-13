# Deployment Guide

This guide covers deployment strategies for the DevOps Demo API.

## Table of Contents

- [Local Development](#local-development)
- [Docker Deployment](#docker-deployment)
- [Kubernetes Deployment](#kubernetes-deployment)
- [Production Considerations](#production-considerations)
- [Troubleshooting](#troubleshooting)

---

## Local Development

### Quick Start

```bash
# Clone repository
git clone https://github.com/yourusername/devops-project.git
cd devops-project

# Run setup script
./setup.sh  # Linux/Mac
# OR
./setup.ps1  # Windows

# Start application
python -m app.main
```

### Manual Setup

```bash
# Create virtual environment
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Run tests
pytest tests/ -v --cov=app

# Start server
python -m app.main
```

**Access**: http://localhost:8000

---

## Docker Deployment

### Build Image

```bash
# Build
docker build -t devops-api:latest .

# Verify
docker images devops-api:latest
```

### Run Container

```bash
# Run in background
docker run -d \
  --name devops-api \
  -p 8000:8000 \
  --restart unless-stopped \
  devops-api:latest

# View logs
docker logs -f devops-api

# Check health
curl http://localhost:8000/health
```

### Docker Compose (Recommended)

```bash
# Start all services
docker-compose up -d

# View status
docker-compose ps

# View logs
docker-compose logs -f

# Stop services
docker-compose down
```

**Services**:

- API: http://localhost:8000
- Prometheus: http://localhost:9090

### Push to Docker Hub

```bash
# Login
docker login

# Tag image
docker tag devops-api:latest yourusername/devops-api:latest
docker tag devops-api:latest yourusername/devops-api:1.0.0

# Push
docker push yourusername/devops-api:latest
docker push yourusername/devops-api:1.0.0
```

---

## Kubernetes Deployment

### Prerequisites

- Kubernetes cluster (Minikube, Kind, GKE, EKS, AKS)
- kubectl configured
- Docker image pushed to registry

### Option 1: Minikube (Local)

#### Setup Minikube

```bash
# Start cluster
minikube start --driver=docker --cpus=2 --memory=4096

# Enable addons
minikube addons enable metrics-server
minikube addons enable ingress

# Verify
kubectl cluster-info
kubectl get nodes
```

#### Deploy Application

```bash
# Apply all manifests
kubectl apply -f k8s/

# Or apply individually
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/hpa.yaml

# Wait for rollout
kubectl rollout status deployment/devops-api-deployment

# Check pods
kubectl get pods -l app=devops-api

# Check service
kubectl get svc devops-api-service
```

#### Access Application

```bash
# Get service URL
minikube service devops-api-service --url

# Or use port forwarding
kubectl port-forward svc/devops-api-service 8000:80

# Test
curl $(minikube service devops-api-service --url)/health
```

#### Monitor Deployment

```bash
# View logs
kubectl logs -l app=devops-api --tail=50 -f

# Check HPA
kubectl get hpa devops-api-hpa

# Describe deployment
kubectl describe deployment devops-api-deployment

# View events
kubectl get events --sort-by='.lastTimestamp'
```

#### Cleanup Minikube

```bash
# Delete resources
kubectl delete -f k8s/

# Stop cluster
minikube stop

# Delete cluster
minikube delete
```

### Option 2: Kind (Kubernetes in Docker)

#### Setup Kind

```bash
# Create cluster
kind create cluster --name devops-demo

# Verify
kubectl cluster-info --context kind-devops-demo

# Load Docker image (if not in registry)
kind load docker-image devops-api:latest --name devops-demo
```

#### Deploy Application

```bash
# Update image pull policy (if using local image)
# In k8s/deployment.yaml, change imagePullPolicy to IfNotPresent

# Apply manifests
kubectl apply -f k8s/

# Check status
kubectl get pods -l app=devops-api
```

#### Access Application

```bash
# Port forward
kubectl port-forward svc/devops-api-service 8000:80

# Test
curl http://localhost:8000/health
```

#### Cleanup Kind

```bash
# Delete cluster
kind delete cluster --name devops-demo
```

### Option 3: Cloud Kubernetes (GKE/EKS/AKS)

#### Google Kubernetes Engine (GKE)

```bash
# Create cluster
gcloud container clusters create devops-demo \
  --zone us-central1-a \
  --num-nodes 3 \
  --machine-type n1-standard-2

# Get credentials
gcloud container clusters get-credentials devops-demo \
  --zone us-central1-a

# Deploy
kubectl apply -f k8s/

# Get external IP
kubectl get svc devops-api-service -w

# Access
curl http://EXTERNAL_IP/health

# Cleanup
gcloud container clusters delete devops-demo --zone us-central1-a
```

#### Amazon EKS

```bash
# Create cluster (requires eksctl)
eksctl create cluster \
  --name devops-demo \
  --region us-east-1 \
  --nodes 3 \
  --node-type t3.medium

# Deploy
kubectl apply -f k8s/

# Get load balancer URL
kubectl get svc devops-api-service

# Cleanup
eksctl delete cluster --name devops-demo --region us-east-1
```

#### Azure AKS

```bash
# Create resource group
az group create --name devops-demo-rg --location eastus

# Create cluster
az aks create \
  --resource-group devops-demo-rg \
  --name devops-demo \
  --node-count 3 \
  --node-vm-size Standard_B2s \
  --generate-ssh-keys

# Get credentials
az aks get-credentials \
  --resource-group devops-demo-rg \
  --name devops-demo

# Deploy
kubectl apply -f k8s/

# Cleanup
az group delete --name devops-demo-rg --yes --no-wait
```

---

## Production Considerations

### 1. Configuration Management

**Environment Variables**:

```yaml
# k8s/deployment.yaml
env:
  - name: ENVIRONMENT
    value: "production"
  - name: LOG_LEVEL
    value: "INFO"
  - name: DATABASE_URL
    valueFrom:
      secretKeyRef:
        name: db-secret
        key: url
```

**Secrets**:

```bash
# Create secret
kubectl create secret generic db-secret \
  --from-literal=url='postgresql://user:pass@host:5432/db'

# Use in deployment
kubectl apply -f k8s/deployment.yaml
```

### 2. Persistent Storage

**For stateful applications**:

```yaml
# Add PersistentVolumeClaim
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: api-data
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 10Gi
```

### 3. Ingress Configuration

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: api-ingress
  annotations:
    cert-manager.io/cluster-issuer: letsencrypt-prod
spec:
  tls:
    - hosts:
        - api.example.com
      secretName: api-tls
  rules:
    - host: api.example.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: devops-api-service
                port:
                  number: 80
```

### 4. Resource Limits

**Production settings**:

```yaml
resources:
  requests:
    memory: "256Mi"
    cpu: "250m"
  limits:
    memory: "512Mi"
    cpu: "1000m"
```

### 5. Multiple Environments

**Create namespaces**:

```bash
kubectl create namespace dev
kubectl create namespace staging
kubectl create namespace production

# Deploy to specific namespace
kubectl apply -f k8s/ -n production
```

### 6. Monitoring & Alerting

**Install Prometheus & Grafana**:

```bash
# Add Helm repo
helm repo add prometheus-community \
  https://prometheus-community.github.io/helm-charts
helm repo update

# Install Prometheus stack
helm install prometheus prometheus-community/kube-prometheus-stack

# Access Grafana
kubectl port-forward svc/prometheus-grafana 3000:80
# Default: admin/prom-operator
```

### 7. Backup Strategy

```bash
# Backup Kubernetes manifests
kubectl get all -n production -o yaml > backup.yaml

# Backup with Velero
velero install --provider aws --plugins velero/velero-plugin-for-aws:v1.2.0
velero backup create devops-backup --include-namespaces production
```

### 8. Security Hardening

**Network Policies**:

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: api-network-policy
spec:
  podSelector:
    matchLabels:
      app: devops-api
  policyTypes:
    - Ingress
    - Egress
  ingress:
    - from:
        - podSelector:
            matchLabels:
              role: frontend
      ports:
        - protocol: TCP
          port: 8000
```

**Pod Security Policy**:

```yaml
apiVersion: policy/v1beta1
kind: PodSecurityPolicy
metadata:
  name: restricted
spec:
  privileged: false
  allowPrivilegeEscalation: false
  runAsUser:
    rule: MustRunAsNonRoot
  fsGroup:
    rule: RunAsAny
  seLinux:
    rule: RunAsAny
```

### 9. Disaster Recovery

**Multi-region deployment**:

```bash
# Deploy to multiple regions
kubectl config use-context gke_project_us-central1
kubectl apply -f k8s/

kubectl config use-context gke_project_europe-west1
kubectl apply -f k8s/

# Setup global load balancer
# (Cloud-specific configuration)
```

### 10. Cost Optimization

**Vertical Pod Autoscaler**:

```yaml
apiVersion: autoscaling.k8s.io/v1
kind: VerticalPodAutoscaler
metadata:
  name: api-vpa
spec:
  targetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: devops-api-deployment
  updatePolicy:
    updateMode: "Auto"
```

**Cluster Autoscaler**:

```bash
# Enable on GKE
gcloud container clusters update devops-demo \
  --enable-autoscaling \
  --min-nodes 1 \
  --max-nodes 10

# Enable on EKS
eksctl utils update-cluster-autoscaler \
  --cluster devops-demo \
  --approve
```

---

## Troubleshooting

### Pods Not Starting

```bash
# Check pod status
kubectl get pods -l app=devops-api

# Describe pod
kubectl describe pod <pod-name>

# View logs
kubectl logs <pod-name>

# Common issues:
# - ImagePullBackOff: Check image name and registry credentials
# - CrashLoopBackOff: Check application logs
# - Pending: Check node resources
```

### Service Not Accessible

```bash
# Check service
kubectl get svc devops-api-service

# Check endpoints
kubectl get endpoints devops-api-service

# Test from within cluster
kubectl run test --rm -it --image=busybox -- /bin/sh
# Inside pod:
wget -O- http://devops-api-service/health

# Common issues:
# - Wrong selector labels
# - Port mismatch
# - Network policy blocking
```

### HPA Not Scaling

```bash
# Check HPA status
kubectl get hpa devops-api-hpa

# Check metrics
kubectl top pods -l app=devops-api

# Check metrics-server
kubectl get deployment metrics-server -n kube-system

# Common issues:
# - Metrics server not installed
# - Resource requests not set
# - HPA misconfigured
```

### High Memory Usage

```bash
# Check pod resources
kubectl top pods -l app=devops-api

# Check for memory leaks
kubectl exec -it <pod-name> -- /bin/sh
# Inside pod:
ps aux
free -m

# Solutions:
# - Increase memory limits
# - Fix memory leaks in code
# - Reduce replica count
```

### Rollout Failed

```bash
# Check rollout status
kubectl rollout status deployment/devops-api-deployment

# View rollout history
kubectl rollout history deployment/devops-api-deployment

# Rollback to previous version
kubectl rollout undo deployment/devops-api-deployment

# Rollback to specific revision
kubectl rollout undo deployment/devops-api-deployment --to-revision=2
```

---

## Maintenance

### Update Deployment

```bash
# Update image
kubectl set image deployment/devops-api-deployment \
  api=yourusername/devops-api:2.0.0

# Or edit directly
kubectl edit deployment devops-api-deployment

# Watch rollout
kubectl rollout status deployment/devops-api-deployment
```

### Scale Manually

```bash
# Scale up
kubectl scale deployment devops-api-deployment --replicas=5

# Scale down
kubectl scale deployment devops-api-deployment --replicas=2
```

### View Logs

```bash
# All pods
kubectl logs -l app=devops-api --tail=100 -f

# Specific pod
kubectl logs <pod-name> -f

# Previous container (after restart)
kubectl logs <pod-name> --previous
```

### Execute Commands

```bash
# Open shell
kubectl exec -it <pod-name> -- /bin/bash

# Run command
kubectl exec <pod-name> -- python --version

# Copy files
kubectl cp <pod-name>:/app/logs/app.log ./local.log
```

---

## CI/CD Integration

### GitHub Actions

The CI/CD pipeline automatically:

1. Runs tests
2. Scans for security issues
3. Builds Docker image
4. Pushes to registry
5. Deploys to Kubernetes

**Required Secrets**:

```bash
# In GitHub Settings → Secrets:
DOCKER_USERNAME=yourusername
DOCKER_PASSWORD=your-token
KUBE_CONFIG=base64-encoded-kubeconfig
```

**Generate kubeconfig**:

```bash
# Encode kubeconfig
cat ~/.kube/config | base64 -w 0

# Add to GitHub secrets
```

### Manual Deployment

```bash
# Build and push
docker build -t yourusername/devops-api:1.0.1 .
docker push yourusername/devops-api:1.0.1

# Update Kubernetes
kubectl set image deployment/devops-api-deployment \
  api=yourusername/devops-api:1.0.1

# Verify
kubectl rollout status deployment/devops-api-deployment
```

---

## Quick Reference

```bash
# Health check
curl http://localhost:8000/health

# View metrics
curl http://localhost:8000/metrics

# Check pods
kubectl get pods -l app=devops-api

# Check logs
kubectl logs -l app=devops-api --tail=20

# Check HPA
kubectl get hpa

# Scale
kubectl scale deployment devops-api-deployment --replicas=5

# Update
kubectl set image deployment/devops-api-deployment api=new-image:tag

# Rollback
kubectl rollout undo deployment/devops-api-deployment

# Delete
kubectl delete -f k8s/
```

---

**For more information, see [README.md](../README.md)**
