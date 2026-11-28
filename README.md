# DevSecOps Pipeline: Secure CI/CD with Progressive Delivery

A GitHub Actions pipeline that scans Terraform, dependencies and container images, signs images with Cosign, authenticates to AWS through OIDC (no long-lived keys), and deploys through Argo CD and Argo Rollouts using canary releases with automatic rollback.

**Status:** In progress. Tick each box below only after you have run it successfully.

## Architecture

```mermaid
flowchart LR
  Dev[Push to main] --> GHA[GitHub Actions]
  GHA --> CK[Checkov: Terraform scan]
  GHA --> TF[Trivy: deps + image scan]
  CK --> OK{All pass?}
  TF --> OK
  OK -->|yes| OIDC[AWS OIDC role]
  OIDC --> ECR[(Amazon ECR)]
  ECR --> SIGN[Cosign keyless signature]
  SIGN --> GIT[Commit new tag to k8s/rollout.yaml]
  GIT --> ARGO[Argo CD sync]
  ARGO --> ROLL[Argo Rollouts canary]
  ROLL --> AN{Health analysis}
  AN -->|pass| FULL[100% traffic]
  AN -->|fail| RB[Automatic rollback]
```

## Stack

GitHub Actions, Trivy, Checkov, Cosign, AWS OIDC, ECR, Terraform, Argo CD, Argo Rollouts, Kubernetes (kind or EKS)

## Roadmap

- [ ] Terraform: ECR (KMS, immutable tags, scan on push), GitHub OIDC provider and least-privilege role
- [ ] CI: Checkov and Trivy scans pass
- [ ] Image pushed to ECR through OIDC and signed with Cosign
- [ ] Argo CD syncs the app
- [ ] Canary release succeeds
- [ ] Bad release is rolled back automatically (screenshot in `docs/`)

## Setup

1. `./setup.sh <github-username> <aws-account-id> [region]`
2. `cd terraform && terraform init && terraform apply`
3. GitHub repo: Settings, Secrets and variables, Actions, Variables. Add `AWS_ROLE_ARN` (from the `role_arn` output) and `AWS_REGION`.
4. `git add . && git commit -m "Initial pipeline" && git push` and watch the Actions tab.
5. Once the pipeline is green and has committed an image tag: `./scripts/kind-setup.sh`
6. Watch the canary: `kubectl argo rollouts get rollout devsecops-demo -n demo -w`

## Demo: failed release triggers rollback

In `app/app.py`, change the `/healthz` handler to `return jsonify(status="down"), 500`, then commit and push. The canary analysis fails and Argo Rollouts aborts and rolls back to the stable version. Revert the change afterwards.

## Verify a signature

```bash
cosign verify <account-id>.dkr.ecr.<region>.amazonaws.com/devsecops-demo@sha256:<digest> \
  --certificate-identity-regexp "^https://github.com/<github-username>/devsecops-pipeline/" \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
```

## Cost and cleanup

ECR and the OIDC provider cost almost nothing, and the KMS key is about $1 per month. Run `terraform destroy` in `terraform/` when finished, and `kind delete cluster --name devsecops` for the local cluster.

## Notes

- Image tags are immutable, so re-running a workflow for the same commit fails at the push step. Push a new commit instead.
- The ECR pull secret expires after 12 hours. Re-run `./scripts/ecr-pull-secret.sh` if pods show `ImagePullBackOff`.
