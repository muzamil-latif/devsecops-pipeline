#!/usr/bin/env bash
# Creates/refreshes the image pull secret for private ECR (token lasts 12 hours).
set -euo pipefail
REGION="${AWS_REGION:-ap-south-1}"
ACCOUNT="$(aws sts get-caller-identity --query Account --output text)"
kubectl create namespace demo --dry-run=client -o yaml | kubectl apply -f -
kubectl -n demo create secret docker-registry ecr-pull \
  --docker-server="${ACCOUNT}.dkr.ecr.${REGION}.amazonaws.com" \
  --docker-username=AWS \
  --docker-password="$(aws ecr get-login-password --region "${REGION}")" \
  --dry-run=client -o yaml | kubectl apply -f -
echo "ecr-pull secret ready in namespace demo"
