#!/usr/bin/env bash
# Usage: ./setup.sh <github-username> <aws-account-id> [aws-region]
set -euo pipefail
GH_USER="${1:?usage: ./setup.sh <github-username> <aws-account-id> [region]}"
ACCOUNT="${2:?usage: ./setup.sh <github-username> <aws-account-id> [region]}"
REGION="${3:-ap-south-1}"

for f in k8s/rollout.yaml argocd/application.yaml README.md; do
  sed -i.bak \
    -e "s|__GITHUB_USER__|${GH_USER}|g" \
    -e "s|__AWS_ACCOUNT_ID__|${ACCOUNT}|g" \
    -e "s|__AWS_REGION__|${REGION}|g" "$f"
  rm -f "$f.bak"
done

cat > terraform/terraform.tfvars <<TFV
github_user = "${GH_USER}"
aws_region  = "${REGION}"
TFV

echo "Done. Next: cd terraform && terraform init && terraform apply"
