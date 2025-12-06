# Gitop Platform

GitOps repository for multi-environment Kubernetes deployments using ArgoCD with simplified single-source configuration.

## 📁 Repository Structure

```
gitops/
├── clusters/              # Environment-specific configurations
│   ├── dev/               # Development environment
│   │   ├── addons/        # Infrastructure addons with external values
│   │   │   ├── goldilocks/
│   │   │   │   ├── appset.yaml    # ArgoCD Application
│   │   │   │   └── values.yaml    # External configuration
│   │   │   └── longhorn/
│   │   │       ├── appset.yaml
│   │   │       └── values.yaml
│   │   └── apps/          # Application deployments
│   │       ├── bilbao/appset.yaml
│   │       ├── monaco/appset.yaml
│   │       └── maranello/appset.yaml
│   ├── qa/                # QA environment (same structure)
│   ├── staging/           # Staging environment (same structure)
│   └── prod/              # Production environment (same structure)
└── docs/                  # Documentation
```

## 🎯 Architecture Overview

### Single-Source Configuration
All applications use **single-source** pattern pointing to the `borneo` repository:

```yaml
# Application pattern
source:
  repoURL: https://gitea.plub.com/PLUB-S.A/borneo.git
  targetRevision: main
  path: helm/charts/{app}
  helm:
    valueFiles:
      - values.yaml      # Base configuration
      - {env}.yaml       # Environment-specific overrides
```

### Multi-Source for Addons
Infrastructure addons use **multi-source** pattern with external configuration:

```yaml
# Addon pattern
sources:
  - repoURL: https://charts.{vendor}.com  # Official Helm chart
    chart: {addon}
    helm:
      valueFiles:
        - $gitops/clusters/{env}/addons/{addon}/values.yaml
  - repoURL: https://gitea.plub.com/PLUB-S.A/gitops.git  # Configuration repo
    ref: gitops
```

## 🎯 GitOps Principles

This repository follows GitOps best practices:

- **🔄 Declarative**: Everything is declared in Git
- **🤖 Automated**: ArgoCD automatically syncs desired state
- **👁️ Observable**: All changes are tracked and auditable
- **🛡️ Secure**: Git as single source of truth with RBAC

## 🚀 Quick Start

### Prerequisites
- Kubernetes cluster (1.20+)
- ArgoCD installed and configured
- Access to `borneo` repository for application charts
- `kubectl` configured

### 1. Deploy Applications

Applications are automatically synced from the `borneo` repository:

```bash
# Applications use single-source configuration from borneo
# No manual value files needed in gitops repo
```

### 2. Deploy Addons

```bash
# Apply addon configurations for an environment
kubectl apply -f clusters/dev/addons/
```

### 3. Add New Environment-Specific Addon Config

```bash
# Create addon values
mkdir -p clusters/new-env/addons/goldilocks
cat > clusters/new-env/addons/goldilocks/values.yaml << EOF
dashboard:
  replicaCount: 2
  resources:
    requests:
      cpu: "10m"
      memory: "32Mi"
EOF
```

## 🌍 Environments

### Development (`clusters/dev/`)
- **Purpose**: Development and feature testing
- **Sync**: Automatic from `main` branch
- **Resources**: Minimal resource allocation

### QA (`clusters/qa/`)
- **Purpose**: Quality assurance and integration testing
- **Sync**: Manual approval required
- **Resources**: Moderate resource allocation

### Staging (`clusters/staging/`)
- **Purpose**: Pre-production validation
- **Sync**: Manual approval required
- **Resources**: Production-like resources

### Production (`clusters/prod/`)
- **Purpose**: Live production workloads
- **Sync**: Manual approval with additional gates
- **Resources**: Full production resources

## 🔧 Application Management

### Configuration Locations

**Applications**: All values in `borneo` repository
```
borneo/helm/charts/{app}/
├── values.yaml      # Base configuration
├── dev.yaml         # Dev environment overrides
├── qa.yaml          # QA environment overrides  
├── staging.yaml     # Staging environment overrides
└── prod.yaml        # Production environment overrides
```

**Addons**: Environment-specific values in `gitops` repository
```
gitops/clusters/{env}/addons/{addon}/
└── values.yaml      # Environment-specific addon config
```

### Add New Application

Applications are managed in the `borneo` repository. In the `gitops` repository:

1. **Create ApplicationSet**:
```yaml
# clusters/{env}/apps/{app}/appset.yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: my-app
spec:
  source:
    repoURL: https://gitea.plub.com/PLUB-S.A/borneo.git
    targetRevision: main
    path: helm/charts/my-app
    helm:
      valueFiles:
        - values.yaml
        - dev.yaml
```

### Update Application

**Values changes**: Update in `borneo` repository
```bash
# In borneo repository
vim helm/charts/my-app/dev.yaml
git commit -m "feat(my-app): update dev config"
```

**Deployment changes**: ArgoCD syncs automatically from `borneo`

## 📊 Monitoring & Observability

### Available Addons

- **ArgoCD**: GitOps operator with SSO/RBAC configuration
- **Goldilocks**: VPA resource recommendations with external values
- **Longhorn**: Persistent storage with environment-specific config
- **External-DNS**: Automatic DNS management
- **Metrics Server**: Resource metrics collection

All addons use **external values files** for better maintainability.

### Configuration Pattern

```yaml
# Multi-source pattern for addons
sources:
  - repoURL: https://charts.{vendor}.com
    chart: {addon}
    helm:
      valueFiles:
        - $gitops/clusters/{env}/addons/{addon}/values.yaml
  - repoURL: gitops-repo
    ref: gitops
```

### ArgoCD Dashboard

```bash
# Access ArgoCD UI
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

Navigate to: https://localhost:8080

## 🛠️ Development Workflow

### 1. Feature Development
```bash
# Create feature branch
git checkout -b feature/new-app

# Make changes to application configs
# Commit and push
git commit -m "feat: add new application"
git push origin feature/new-app
```

### 2. Environment Promotion
```bash
# Dev → QA
git checkout main
git merge feature/new-app
git push origin main

# QA → Staging (manual sync in ArgoCD)
# Staging → Prod (manual sync with approvals)
```

## 🔒 Security & RBAC

- All environments use separate namespaces
- RBAC policies enforce environment isolation
- Git history provides complete audit trail
- Secrets managed via External Secrets Operator

## 📝 Best Practices

### Application Configuration
- **Single-source**: All app values in `borneo` repository
- **Environment-specific**: Use `{env}.yaml` files for overrides
- **Base + Override**: `values.yaml` + `{env}.yaml` pattern
- Use semantic versioning for image tags
- Define resource limits and requests
- Include health checks (liveness/readiness probes)

### Addon Configuration  
- **External values**: No inline configuration in ApplicationSets
- **Environment-specific**: Separate `values.yaml` per environment
- **Multi-source**: Official charts + custom configuration

### Git Workflow
- **Applications**: Changes go to `borneo` repository
- **Infrastructure**: Changes go to `gitops` repository  
- Use descriptive commit messages
- Create pull requests for production changes
- Tag releases for production deployments

### Repository Separation
- **`borneo`**: Application code, charts, and values
- **`gitops`**: Infrastructure definitions and addon configs
- **Single source of truth**: Avoid configuration duplication

## 🔍 Troubleshooting

### Common Commands

```bash
# Check ArgoCD application status
kubectl get applications -n argocd

# View application details
kubectl describe application my-app -n argocd

# Force sync application
kubectl patch application my-app -n argocd --type merge -p='{"operation":{"sync":{"revision":"HEAD"}}}'

# Check pod status in environment
kubectl get pods -n my-app-dev
```

### Common Issues

1. **Sync Stuck**: Check for resource conflicts or validation errors
2. **Image Pull Errors**: Verify image registry access and credentials
3. **Resource Limits**: Check cluster capacity and resource quotas
