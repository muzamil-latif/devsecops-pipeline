#!/usr/bin/env bash
# Local cluster + Argo CD + Argo Rollouts, then registers the app.
# Requires: docker, kind, kubectl, aws CLI (logged in)
set -euo pipefail
cd "$(dirname "$0")/.."

kind create cluster --name devsecops || echo "cluster already exists"

kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n argocd --server-side -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

kubectl create namespace argo-rollouts --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n argo-rollouts -f https://github.com/argoproj/argo-rollouts/releases/latest/download/install.yaml

./scripts/ecr-pull-secret.sh

kubectl -n argocd rollout status deploy/argocd-server --timeout=300s
kubectl apply -f argocd/application.yaml

echo
echo "Argo CD admin password:"
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo
echo "UI: kubectl -n argocd port-forward svc/argocd-server 8080:443  ->  https://localhost:8080 (user: admin)"
echo "Watch rollout: kubectl argo rollouts get rollout devsecops-demo -n demo -w"
