# Environment Configuration

Environment-specific configuration for GitOps deployments using ArgoCD.

## Overview

This environment automatically syncs applications from the borneo repository and manages infrastructure addons with external configuration.

## Structure

```
{env}/
├── root-applications.yaml    # Combined ApplicationSets (auto-discovers apps & addons)
├── apps/                     # Application deployments (auto-discovered)
│   └── {app}/appset.yaml     # Individual application configuration
└── addons/                   # Infrastructure addons (auto-discovered)
    └── {addon}/
        ├── appset.yaml       # Addon deployment configuration
        └── values.yaml       # Environment-specific addon configuration
```

## Configuration Patterns

### Applications
- **Source**: Borneo repository (`helm/charts/{app}`)
- **Values**: Base (`values.yaml`) + Environment override (`{env}.yaml`)
- **Discovery**: Automatic via ApplicationSet directory scanning

### Addons  
- **Source**: Official Helm charts + External values
- **Configuration**: Environment-specific `values.yaml` files
- **Discovery**: Automatic via ApplicationSet directory scanning

## Deployment

### Bootstrap
```bash
# Deploy all discovered applications and addons
kubectl apply -f root-applications.yaml
```

### Individual Components
```bash
# Deploy specific application or addon
kubectl apply -f apps/{app}/appset.yaml
kubectl apply -f addons/{addon}/appset.yaml
```

## Management

### Adding Components
1. **Applications**: Add to borneo repo + create appset.yaml
2. **Addons**: Create addon directory with appset.yaml + values.yaml
3. **Auto-discovery**: ApplicationSets automatically detect new directories

### Configuration Updates
- **Application values**: Update in borneo repository
- **Addon configuration**: Update local values.yaml files
- **Sync**: ArgoCD handles automatic synchronization

## Monitoring

### ArgoCD Access
```bash
kubectl port-forward svc/argocd-server -n argocd 8080:443
# Access: https://localhost:8080
```

### Status Commands
```bash
# All components
kubectl get applications -n argocd

# Specific component
kubectl describe application {name} -n argocd
```

## Troubleshooting

```bash
# Force sync
kubectl patch application {name} -n argocd --type merge -p='{"operation":{"sync":{"revision":"HEAD"}}}'

# Check component status
kubectl get pods -n {namespace}
```

## Notes

- **Auto-discovery**: New components are automatically detected
- **External configuration**: No hardcoded values in ApplicationSets  
- **Environment isolation**: Each environment manages its own configuration