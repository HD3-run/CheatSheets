terraform {
  required_version = ">= 1.10.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.92"
    }
  }

  # S3 backend settings are supplied by an environment-specific -backend-config file.
  backend "s3" {}
}
