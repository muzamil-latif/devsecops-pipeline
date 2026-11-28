variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "github_user" {
  type        = string
  description = "Your GitHub username (owner of the repo)"
}

variable "github_repo" {
  type    = string
  default = "devsecops-pipeline"
}

variable "ecr_repo_name" {
  type    = string
  default = "devsecops-demo"
}
