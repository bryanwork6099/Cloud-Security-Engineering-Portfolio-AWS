terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Source / management account
provider "aws" {
  region              = var.aws_region
  allowed_account_ids = [var.source_account_id]

  default_tags {
    tags = {
      Project     = "AWS-Cloud-Security-Engineering-Portfolio"
      Environment = "Testing"
      ManagedBy   = "Terraform"
      ProjectID   = "05-Centralized-Logging"
    }
  }
}

# Target / log archive account
provider "aws" {
  alias               = "archive"
  region              = var.aws_region
  allowed_account_ids = [var.archive_account_id]

  assume_role {
    role_arn    = "arn:aws:iam::${var.archive_account_id}:role/${var.archive_role_name}"
    external_id = var.archive_external_id
  }

  default_tags {
    tags = {
      Project     = "AWS-Cloud-Security-Engineering-Portfolio"
      Environment = "Testing"
      ManagedBy   = "Terraform"
      ProjectID   = "05-Centralized-Logging"
    }
  }
}
