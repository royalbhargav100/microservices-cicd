# 🚀 Microservices CI/CD Pipeline on AWS EKS

A **production-ready** end-to-end microservices project with full CI/CD pipelines, Terraform infrastructure, Kubernetes deployments, and Helm charts — based on DevOps best practices.

---

## 📋 Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [Project Structure](#project-structure)
3. [Core Principles](#core-principles)
4. [Tech Stack](#tech-stack)
5. [Prerequisites](#prerequisites)
6. [Local Development Setup](#local-development-setup)
7. [Terraform Infrastructure Setup](#terraform-infrastructure-setup)
8. [CI Pipeline Explained](#ci-pipeline-explained)
9. [CD Pipeline Explained](#cd-pipeline-explained)
10. [Deployment Strategies](#deployment-strategies)
11. [Kubernetes & Helm](#kubernetes--helm)
12. [Environment Strategy](#environment-strategy)
13. [GitHub Secrets Setup](#github-secrets-setup)
14. [Running Tests](#running-tests)
15. [Handling Multiple Microservices](#handling-multiple-microservices)
16. [Troubleshooting](#troubleshooting)

---

## 🏗 Architecture Overview

```
Developer
   │
   ▼ git push
GitHub Repository
   │
   ▼ Webhook trigger
CI Pipeline (GitHub Actions)
   ├── Code Commit detected
   ├── Install dependencies
   ├── Run Unit Tests
   ├── Run Integration Tests
   ├── Static Code Analysis (SonarQube)
   ├── Build Docker Image
   ├── Security Scan (Trivy)
   └── Push to AWS ECR (Registry)
         │
         ▼
CD Pipeline (GitHub Actions)
   ├── Stage 1 → Deploy to Dev    (automatic, smoke tests)
   ├── Stage 2 → Deploy to Staging (auto after dev, integration + API tests)
   └── Stage 3 → Deploy to Prod   (manual approval, canary → full rollout)
         │
         ▼
AWS EKS Cluster
   ├── Helm Chart Deployments
   ├── HPA (Auto-scaling)
   ├── Readiness / Liveness Probes
   └── ConfigMaps + Secrets per environment
```

---

## 📁 Project Structure

```
microservices-cicd/
│
├── .github/
│   └── workflows/
│       ├── ci.yml              # Main CI — detects changed services
│       ├── reusable-ci.yml     # Reusable CI template (shared library pattern)
│       ├── cd.yml              # CD — Dev → Staging → Prod pipeline
│       └── terraform.yml       # Terraform plan/apply workflow
│
├── services/
│   ├── user-service/           # User microservice (port 3001)
│   │   ├── src/
│   │   │   ├── index.js        # Express app + routes
│   │   │   └── index.test.js   # Unit tests (Jest + Supertest)
│   │   ├── Dockerfile          # Multi-stage production Dockerfile
│   │   ├── package.json
│   │   ├── jest.config.js
│   │   └── .env.example
│   │
│   ├── order-service/          # Order microservice (port 3002)
│   │   └── ...
│   │
│   └── product-service/        # Product microservice (port 3003)
│       └── ...
│
├── terraform/
│   ├── modules/
│   │   ├── vpc/                # VPC, subnets, NAT gateways, route tables
│   │   ├── eks/                # EKS cluster, node groups, IAM roles
│   │   └── ecr/                # ECR repositories + lifecycle policies
│   │
│   └── environments/
│       ├── dev/                # Dev infra (small nodes, 2 AZs)
│       ├── staging/            # Staging infra (medium nodes, 2 AZs)
│       └── prod/               # Prod infra (large nodes, 3 AZs, HA)
│
├── helm/
│   └── microservice-chart/     # Shared Helm chart for ALL services
│       ├── Chart.yaml
│       ├── values.yaml         # Default values
│       └── templates/
│           ├── _helpers.tpl    # Template helpers
│           ├── deployment.yaml # Deployment with rolling update
│           ├── service.yaml    # ClusterIP service
│           ├── hpa.yaml        # Horizontal Pod Autoscaler
│           ├── configmap.yaml  # ConfigMap
│           └── serviceaccount.yaml + PodDisruptionBudget
│
├── k8s/
│   ├── base/
│   │   ├── namespaces.yaml     # dev / staging / prod namespaces
│   │   └── ingress.yaml        # NGINX ingress routing
│   │
│   └── overlays/               # Per-environment Helm value overrides
│       ├── dev/
│       ├── staging/
│       └── prod/
│
├── scripts/
│   ├── smoke-test.sh           # Health check after dev deploy
│   ├── integration-test.sh     # Full API integration tests on staging
│   ├── api-test.sh             # API contract validation
│   └── check-metrics.sh        # Canary health check before full rollout
│
├── nginx/
│   └── nginx.conf              # Local dev API gateway
│
├── docker-compose.yml          # Local dev: all services + MongoDB + NGINX
├── .gitignore
└── README.md
```

---

## 🎯 Core Principles

Each microservice follows these rules (as shown in the source images):

| Principle | Implementation |
|-----------|----------------|
| Own repository / service folder | `services/user-service`, `order-service`, `product-service` |
| Own CI/CD pipeline | Separate pipeline jobs per service, triggered by path changes |
| Deploy independently | Each service has its own Helm release |
| No tight coupling | Services communicate via HTTP, not shared databases |

---

## 🛠 Tech Stack

| Layer | Technology |
|-------|-----------|
| Language | Node.js 20 + Express |
| Containerisation | Docker (multi-stage builds) |
| Registry | AWS ECR |
| Orchestration | AWS EKS (Kubernetes 1.29) |
| Package Manager | Helm 3 |
| Infrastructure | Terraform >= 1.5 |
| CI/CD | GitHub Actions |
| Code Quality | SonarQube (optional) |
| Security Scan | Trivy |
| Local Dev | Docker Compose + NGINX |
| Testing | Jest + Supertest |

---

## ✅ Prerequisites

Make sure you have these tools installed locally:

```bash
# Check versions
node --version        # >= 20
docker --version      # >= 24
terraform --version   # >= 1.5
helm version          # >= 3.13
aws --version         # >= 2.0
kubectl version       # >= 1.29
```

Install AWS CLI and configure:
```bash
aws configure
# AWS Access Key ID: <your-key>
# AWS Secret Access Key: <your-secret>
# Default region: us-east-1
# Default output format: json
```

---

## 💻 Local Development Setup

### Step 1 — Clone the repo
```bash
git clone https://github.com/your-org/microservices-cicd.git
cd microservices-cicd
```

### Step 2 — Create .env files for each service
```bash
cp services/user-service/.env.example    services/user-service/.env
cp services/order-service/.env.example   services/order-service/.env
cp services/product-service/.env.example services/product-service/.env
```

### Step 3 — Start all services with Docker Compose
```bash
docker-compose up --build
```

This starts:
- MongoDB on port `27017`
- user-service on port `3001`
- order-service on port `3002`
- product-service on port `3003`
- NGINX API Gateway on port `80`

### Step 4 — Test the services
```bash
# Health checks
curl http://localhost:3001/health
curl http://localhost:3002/health
curl http://localhost:3003/health

# Via gateway
curl http://localhost/api/users
curl http://localhost/api/orders
curl http://localhost/api/products
```

### Step 5 — Run services individually (without Docker)
```bash
cd services/user-service
npm install
npm run dev       # uses nodemon for hot reload
```

---

## 🌍 Terraform Infrastructure Setup

### First-time setup — create S3 backend bucket

Before running Terraform, create the S3 state bucket and DynamoDB lock table:

```bash
# Create S3 bucket for state
aws s3api create-bucket \
  --bucket my-terraform-state-bucket \
  --region us-east-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket my-terraform-state-bucket \
  --versioning-configuration Status=Enabled

# Enable encryption
aws s3api put-bucket-encryption \
  --bucket my-terraform-state-bucket \
  --server-side-encryption-configuration '{
    "Rules": [{"ApplyServerSideEncryptionByDefault": {"SSEAlgorithm": "AES256"}}]
  }'

# Create DynamoDB table for state locking
aws dynamodb create-table \
  --table-name terraform-state-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
```

Then update the bucket name in all three `main.tf` environment files:
```hcl
# terraform/environments/dev/main.tf
backend "s3" {
  bucket = "my-terraform-state-bucket"   # ← Replace this
  ...
}
```

### Deploy Dev Infrastructure
```bash
cd terraform/environments/dev
terraform init
terraform plan
terraform apply
```

### Deploy Staging Infrastructure
```bash
cd terraform/environments/staging
terraform init
terraform plan
terraform apply
```

### Deploy Prod Infrastructure
```bash
cd terraform/environments/prod
terraform init
terraform plan
terraform apply   # Requires manual approval in GitHub
```

### Connect kubectl to EKS
```bash
# After terraform apply, run:
aws eks update-kubeconfig \
  --name microservices-cluster-dev \
  --region us-east-1

# Verify
kubectl get nodes
kubectl get namespaces
```

### Apply Kubernetes namespaces
```bash
kubectl apply -f k8s/base/namespaces.yaml
```

---

## 🔵 CI Pipeline Explained

The CI pipeline runs on every push and pull request.

### Flow (per service)

```
Step 1 → Code Commit          (git push triggers webhook)
Step 2 → Trigger Pipeline     (GitHub Actions detects path changes)
Step 3 → Install Dependencies (npm ci)
Step 4 → Run Unit Tests       (jest --testPathPattern=unit)
Step 5 → Run Integration Tests(jest --testPathPattern=integration)
Step 6 → Static Code Analysis (SonarQube scan)
Step 7 → Build Docker Image   (multi-stage Dockerfile)
Step 8 → Security Scan        (Trivy for CRITICAL/HIGH CVEs)
Step 9 → Push to ECR Registry (tagged with branch-sha)
```

### Smart change detection

The CI uses `dorny/paths-filter` to only build services that actually changed:
```yaml
# Only user-service CI runs if services/user-service/** changed
user-service:
  - 'services/user-service/**'
```

### Image tagging strategy

Images are tagged as: `<branch>-<short-sha>` (e.g., `main-a1b2c3d4`)

Production images get an additional tag: `prod-<short-sha>`

---

## 🟢 CD Pipeline Explained

The CD pipeline triggers automatically after a successful CI on `main`.

### Stage 1 — Deploy to Dev (automatic)
```
CI passes → Deploy all 3 services to 'dev' namespace
          → Run smoke tests (health checks)
          → ✅ Pass → trigger Stage 2
```

### Stage 2 — Deploy to Staging (automatic after Dev)
```
Dev passes → Deploy to 'staging' namespace
           → Run integration tests (full CRUD)
           → Run API contract tests
           → ✅ Pass → wait for manual approval
```

### Stage 3 — Deploy to Production (manual approval required)
```
Staging passes + Approval → Canary deploy (1 pod, ~20% traffic)
                          → Monitor for 5 minutes
                          → check-metrics.sh validates health
                          → Full rollout (all pods updated)
                          → Remove canary
                          → Tag ECR image as 'prod-<sha>'
```

### Manual rollback
```bash
# Via GitHub Actions UI — trigger cd.yml with environment=rollback
# Or directly:
helm rollback user-service --namespace prod
helm rollback order-service --namespace prod
helm rollback product-service --namespace prod
```

---

## 🚢 Deployment Strategies

The project implements all three strategies from the source images:

### Rolling Deployment (Default in Helm chart)
Used for Dev and Staging. Updates pods gradually with zero downtime.
```yaml
strategy:
  type: RollingUpdate
  rollingUpdate:
    maxSurge: 1         # 1 extra pod created during update
    maxUnavailable: 0   # No pods taken down until new one is ready
```

### Canary Deployment (Production)
Used in Stage 3 of the CD pipeline. Routes ~20% traffic to new version before full rollout.
```bash
# CD pipeline deploys: user-service-canary (1 replica = ~20% traffic)
# Monitors for 5 min, then full rollout and removes canary
helm install user-service-canary ./helm/microservice-chart --set replicaCount=1
# ... monitor ...
helm upgrade user-service ./helm/microservice-chart   # full rollout
helm uninstall user-service-canary
```

### Blue-Green Deployment (Manual)
To do a blue-green switch manually:
```bash
# Deploy green version
helm install user-service-green ./helm/microservice-chart \
  --set image.tag=new-version \
  --namespace prod

# Switch traffic by updating the Service selector
kubectl patch svc user-service -n prod \
  -p '{"spec":{"selector":{"version":"green"}}}'

# Remove blue after validation
helm uninstall user-service-blue --namespace prod
```

---

## ⚓ Kubernetes & Helm

### Helm chart — shared library pattern

All three services use the **same Helm chart** with different value files. This avoids duplicate templates and is easier to maintain.

### Deploy a service manually
```bash
# Deploy user-service to dev
helm upgrade --install user-service ./helm/microservice-chart \
  --namespace dev \
  --create-namespace \
  --set image.repository=<account>.dkr.ecr.us-east-1.amazonaws.com/microservices/user-service \
  --set image.tag=main-abc12345 \
  --set service.targetPort=3001 \
  --values k8s/overlays/dev/user-service-values.yaml \
  --wait

# Check status
helm list -n dev
kubectl get pods -n dev
kubectl get hpa -n dev
```

### HPA (Horizontal Pod Autoscaler)
Auto-scales pods based on CPU and Memory:
```yaml
autoscaling:
  enabled: true
  minReplicas: 2
  maxReplicas: 10
  targetCPUUtilizationPercentage: 70
  targetMemoryUtilizationPercentage: 80
```

### ConfigMaps vs Secrets
```yaml
# ConfigMaps — non-sensitive config per environment
configMap:
  enabled: true
  data:
    NODE_ENV: "production"
    LOG_LEVEL: "warn"

# Secrets — for sensitive values (set via kubectl or external-secrets-operator)
kubectl create secret generic user-service-secrets \
  --from-literal=MONGODB_URI='mongodb+srv://...' \
  --namespace prod
```

---

## 🌐 Environment Strategy

| Environment | Purpose | Nodes | Auto-deploy | Approval |
|-------------|---------|-------|-------------|----------|
| Dev | Development, fast feedback | t3.medium x2 | ✅ Yes | ❌ No |
| Staging | Pre-production testing | t3.medium x2 | ✅ Yes (after dev) | ❌ No |
| Prod | Live traffic | t3.large x3 | ❌ No | ✅ Yes |

Each environment has **separate configs** (separate VPCs, separate EKS clusters, separate ECR lifecycle rules).

---

## 🔑 GitHub Secrets Setup

Go to: `Settings → Secrets and variables → Actions → New repository secret`

| Secret Name | Description | Example |
|-------------|-------------|---------|
| `AWS_ACCESS_KEY_ID` | AWS IAM access key | `AKIA...` |
| `AWS_SECRET_ACCESS_KEY` | AWS IAM secret key | `wJalr...` |
| `AWS_ACCOUNT_ID` | 12-digit AWS account ID | `123456789012` |
| `SONAR_TOKEN` | SonarQube token (optional) | `squ_...` |
| `SONAR_HOST_URL` | SonarQube server URL (optional) | `https://sonar.example.com` |

Also create **GitHub Environments** (`Settings → Environments`):
- `dev` — no protection rules
- `staging` — no protection rules
- `prod` — add required reviewers (yourself or team leads)

---

## 🧪 Running Tests

### Unit Tests
```bash
cd services/user-service
npm install
npm test                    # run all tests with coverage
npm run test:unit           # unit tests only
npm run test:integration    # integration tests only
```

### Smoke Tests (requires running cluster)
```bash
chmod +x scripts/*.sh
bash scripts/smoke-test.sh dev
```

### Integration Tests (requires staging cluster)
```bash
bash scripts/integration-test.sh staging
```

### API Contract Tests
```bash
bash scripts/api-test.sh staging
```

---

## 🔧 Handling Multiple Microservices

The project solves the "too many pipelines" problem with two patterns:

### 1. Pipeline Templates (shared library)
`reusable-ci.yml` is called by `ci.yml` for each service:
```yaml
ci-user-service:
  uses: ./.github/workflows/reusable-ci.yml
  with:
    service-name: user-service
    service-port: 3001
```

### 2. Shared Helm Chart
One chart (`helm/microservice-chart`) is reused for all services — only the values file changes per service/environment.

### 3. Version APIs properly
Each service exposes versioned endpoints:
- `GET /api/users` → v1 (current)
- Future: `GET /api/v2/users` → v2 (new)

### Adding a new microservice

1. Create `services/new-service/` with `Dockerfile`, `package.json`, `src/index.js`
2. Add ECR repo in `terraform/modules/ecr/variables.tf`:
   ```hcl
   default = ["user-service", "order-service", "product-service", "new-service"]
   ```
3. Add path filter in `.github/workflows/ci.yml`:
   ```yaml
   new-service:
     - 'services/new-service/**'
   ```
4. Add CI job in `ci.yml` and values files in `k8s/overlays/*/`
5. Run `terraform apply` to create the ECR repo

---

## 🐛 Troubleshooting

### Terraform errors

```bash
# Re-initialise after module changes
terraform init -upgrade

# View state
terraform state list

# Force unlock if state is locked
terraform force-unlock <LOCK_ID>
```

### EKS / kubectl errors

```bash
# Refresh kubeconfig
aws eks update-kubeconfig --name microservices-cluster-dev --region us-east-1

# Check pod logs
kubectl logs -n dev deployment/user-service --tail=100

# Describe pod for events
kubectl describe pod -n dev -l app.kubernetes.io/name=microservice-chart

# Check HPA status
kubectl get hpa -n prod
```

### Helm errors

```bash
# Check Helm release status
helm status user-service -n dev

# View rendered templates (dry run)
helm template user-service ./helm/microservice-chart \
  --values k8s/overlays/dev/user-service-values.yaml

# Rollback to previous revision
helm rollback user-service 1 -n dev

# Full uninstall and reinstall
helm uninstall user-service -n dev
helm upgrade --install user-service ./helm/microservice-chart ...
```

### Docker Compose errors

```bash
# Rebuild images (no cache)
docker-compose build --no-cache

# View logs for a service
docker-compose logs -f user-service

# Reset everything
docker-compose down -v
docker-compose up --build
```

### CI/CD pipeline failures

- **ECR push fails** → Check `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` secrets and IAM permissions
- **EKS access fails** → Ensure the CI IAM role has `eks:UpdateKubeconfig` permission
- **Helm timeout** → Increase `--timeout` or check pod readiness/liveness probes
- **Smoke test fails** → Check service logs: `kubectl logs -n dev deployment/user-service`

---

## 📊 Architecture Diagram Summary

```
┌─────────────────────────────────────────────────────────┐
│                    GitHub Repository                     │
│  user-service/  order-service/  product-service/         │
└────────────────────────┬────────────────────────────────┘
                         │ git push
                         ▼
┌─────────────────────────────────────────────────────────┐
│              GitHub Actions CI (per service)             │
│  Install → Test → Lint → Build → Scan → Push to ECR     │
└────────────────────────┬────────────────────────────────┘
                         │
                         ▼
┌──────────────────── AWS ECR ────────────────────────────┐
│  microservices/user-service     :main-abc12345           │
│  microservices/order-service    :main-abc12345           │
│  microservices/product-service  :main-abc12345           │
└────────────────────────┬────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────┐
│              GitHub Actions CD Pipeline                  │
│                                                         │
│  [Dev] ──auto──► [Staging] ──approval──► [Production]   │
│   ↓ smoke          ↓ integration+API      ↓ canary→full │
└────────────────────────┬────────────────────────────────┘
                         │  Helm deploy
                         ▼
┌─────────────────────────────────────────────────────────┐
│                    AWS EKS Cluster                       │
│                                                         │
│  Namespace: prod                                        │
│  ┌──────────────┐ ┌──────────────┐ ┌────────────────┐  │
│  │ user-service │ │order-service │ │product-service │  │
│  │  HPA: 3-10  │ │  HPA: 3-10  │ │   HPA: 3-10   │  │
│  │  probes ✅  │ │  probes ✅  │ │   probes ✅   │  │
│  └──────────────┘ └──────────────┘ └────────────────┘  │
│                         ↑                               │
│              ConfigMaps + Secrets per env               │
└─────────────────────────────────────────────────────────┘
```

---

## 🤝 Contributing

1. Create a feature branch: `git checkout -b feature/my-feature`
2. Make changes in your service folder only
3. Write tests and ensure `npm test` passes
4. Push and open a Pull Request to `develop`
5. CI runs automatically — fix any failures
6. After review, merge to `main` → auto deploy to Dev → Staging → Prod approval

---

## 📄 License

MIT License — feel free to use this as a template for your own projects.
