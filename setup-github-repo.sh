#!/bin/bash
# ============================================================
#  setup-github-repo.sh
#  Run this ONCE to initialise the git repo and push to GitHub
#  Usage: bash setup-github-repo.sh
# ============================================================

set -e

# ─── CONFIG — edit these 3 lines ────────────────────────────
GITHUB_USERNAME="your-github-username"        # e.g. john-doe
GITHUB_ORG=""                                 # leave empty if personal repo
REPO_NAME="microservices-cicd"
# ────────────────────────────────────────────────────────────

# Resolve owner (org or personal)
OWNER=${GITHUB_ORG:-$GITHUB_USERNAME}
REMOTE="https://github.com/${OWNER}/${REPO_NAME}.git"

echo ""
echo "========================================================"
echo "  Microservices CI/CD — GitHub Repo Setup"
echo "  Repo: https://github.com/${OWNER}/${REPO_NAME}"
echo "========================================================"
echo ""

# ── Step 1: Initialise git ───────────────────────────────────
echo "▶ Step 1: Initialising git repository..."
git init
git config user.name  "${GITHUB_USERNAME}"
git config user.email "${GITHUB_USERNAME}@users.noreply.github.com"
echo "  ✅ Git initialised"

# ── Step 2: Create branch structure ─────────────────────────
echo ""
echo "▶ Step 2: Creating branch structure..."

# Initial commit on main
git add .
git commit -m "chore: initial project setup — microservices CI/CD pipeline

- 3 Node.js microservices (user, order, product)
- GitHub Actions CI/CD pipelines (ci, cd, terraform)
- Terraform modules: VPC, EKS, ECR
- Shared Helm chart with HPA + probes
- K8s overlays for dev / staging / prod
- Docker Compose for local development
- Smoke, integration, API test scripts"

# Create develop branch
git checkout -b develop
git checkout main

echo "  ✅ Branches: main, develop"

# ── Step 3: Add remote ──────────────────────────────────────
echo ""
echo "▶ Step 3: Adding GitHub remote..."
git remote add origin "${REMOTE}"
echo "  ✅ Remote added: ${REMOTE}"

# ── Step 4: Push ────────────────────────────────────────────
echo ""
echo "▶ Step 4: Pushing to GitHub..."
echo "  (You will be prompted for your GitHub credentials)"
echo "  TIP: Use a Personal Access Token (PAT) as your password"
echo ""

git push -u origin main
git push origin develop

echo ""
echo "  ✅ Pushed: main, develop"

# ── Step 5: Print next steps ────────────────────────────────
echo ""
echo "========================================================"
echo "  ✅ REPO PUSHED SUCCESSFULLY!"
echo "  👉 https://github.com/${OWNER}/${REPO_NAME}"
echo "========================================================"
echo ""
echo "NEXT STEPS — complete these in GitHub:"
echo ""
echo "  1. BRANCH PROTECTION (Settings → Branches → Add rule)"
echo "     Branch: main"
echo "     ☑ Require pull request before merging"
echo "     ☑ Require status checks: CI Pipeline"
echo "     ☑ Require branches to be up to date"
echo "     ☑ Restrict who can push"
echo ""
echo "  2. GITHUB SECRETS (Settings → Secrets → Actions)"
echo "     AWS_ACCESS_KEY_ID      → your AWS key"
echo "     AWS_SECRET_ACCESS_KEY  → your AWS secret"
echo "     AWS_ACCOUNT_ID         → your 12-digit account ID"
echo "     SONAR_TOKEN            → (optional) SonarQube token"
echo "     SONAR_HOST_URL         → (optional) SonarQube URL"
echo ""
echo "  3. GITHUB ENVIRONMENTS (Settings → Environments)"
echo "     dev     → no protection rules"
echo "     staging → no protection rules"
echo "     prod    → add required reviewers (yourself)"
echo ""
echo "  4. CODEOWNERS — update .github/CODEOWNERS with your"
echo "     real GitHub usernames / team names"
echo ""
echo "  5. TERRAFORM BACKEND — update bucket name in:"
echo "     terraform/environments/dev/main.tf"
echo "     terraform/environments/staging/main.tf"
echo "     terraform/environments/prod/main.tf"
echo ""
echo "  6. FIRST INFRASTRUCTURE DEPLOY:"
echo "     cd terraform/environments/dev"
echo "     terraform init && terraform apply"
echo ""
echo "  7. TRIGGER CI — make any small change and push to main"
echo "     The CI will auto-detect the change and run"
echo ""
