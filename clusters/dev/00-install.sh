#!/bin/bash

# Set Git credentials for private repositories
REPO_URL_GITOPS=$GIT_URL_GITOPS
REPO_URL_BORNEO=$GIT_URL_BORNEO
REPO_USER=$GIT_USER
REPO_PASSWORD=$GIT_PASSWORD

# Validate required variables
if [[ -z "$REPO_USER" || -z "$REPO_PASSWORD" ]]; then
    echo "ERROR: Missing GIT_USER or GIT_PASSWORD"
    exit 1
fi

if [[ -z "$REPO_URL_GITOPS" ]]; then
    echo "ERROR: Missing GIT_URL_GITOPS"
    exit 1
fi

if [[ -z "$REPO_URL_BORNEO" ]]; then
    echo "ERROR: Missing GIT_URL_BORNEO"
    exit 1
fi

# Create Kubernetes namespaces for ArgoCD and Ingress
kubectl create ns argocd

# --------------------------------------------------------------------------------------------
# Install ArgoCD
# --------------------------------------------------------------------------------------------
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update argo
helm upgrade --install argocd argo/argo-cd -n argocd --version 5.34.5

# Wait for the Deployment to be ready
echo "Waiting for Deployment to be ready..."
kubectl wait --for=condition=available --timeout=300s deployment/argocd-server -n argocd

# ------------------------------------------------------------------------------
# Create secret for GITOPS repository
# ------------------------------------------------------------------------------
kubectl create secret generic gitops-repo-creds -n argocd \
    --from-literal=username="$REPO_USER" \
    --from-literal=password="$REPO_PASSWORD" \
    --from-literal=url="$REPO_URL_GITOPS" \
    --dry-run=client -o yaml | kubectl apply -f -

kubectl label secret gitops-repo-creds -n argocd \
    argocd.argoproj.io/secret-type=repository --overwrite


# ------------------------------------------------------------------------------
# Create secret for BORNEO repository
# ------------------------------------------------------------------------------
kubectl create secret generic borneo-repo-creds -n argocd \
    --from-literal=username="$REPO_USER" \
    --from-literal=password="$REPO_PASSWORD" \
    --from-literal=url="$REPO_URL_BORNEO" \
    --dry-run=client -o yaml | kubectl apply -f -

kubectl label secret borneo-repo-creds -n argocd \
    argocd.argoproj.io/secret-type=repository --overwrite