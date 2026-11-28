output "role_arn" {
  description = "Put this in GitHub repo variable AWS_ROLE_ARN"
  value       = aws_iam_role.ci.arn
}

output "ecr_repository_url" {
  value = aws_ecr_repository.app.repository_url
}
