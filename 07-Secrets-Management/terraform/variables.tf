variable "aws_region" {
  description = "AWS region for Project 07 resources."
  type        = string
  default     = "ap-southeast-1"
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "Environment must be dev, test, or prod."
  }
}

variable "project_name" {
  description = "Project identifier used in resource naming."
  type        = string
  default     = "project07"
}

variable "secret_name" {
  description = "Secrets Manager secret name."
  type        = string
  default     = "project07/app/database/credentials"
}

variable "kms_alias_name" {
  description = "Alias for the dedicated Project 07 KMS key."
  type        = string
  default     = "alias/project07-secrets-key"
}

variable "app_role_name" {
  description = "IAM role assumed by the application."
  type        = string
  default     = "Project07-Secrets-App-Role"
}

variable "rotation_role_name" {
  description = "IAM role assumed by the rotation Lambda."
  type        = string
  default     = "Project07-Secrets-Rotation-Role"
}

variable "rotation_function_name" {
  description = "Secrets rotation Lambda function name."
  type        = string
  default     = "Project07-Secrets-Rotation"
}

variable "backend_table_name" {
  description = "DynamoDB table used as an isolated synthetic credential backend."
  type        = string
  default     = "project07-synthetic-credential-backend"
}

variable "rotation_schedule_expression" {
  description = "Secrets Manager rotation schedule."
  type        = string
  default     = "rate(30 days)"
}

variable "secret_recovery_window_days" {
  description = "Recovery window for secret deletion."
  type        = number
  default     = 30

  validation {
    condition = (
      var.secret_recovery_window_days >= 7 &&
      var.secret_recovery_window_days <= 30
    )
    error_message = "The recovery window must be between 7 and 30 days."
  }
}

variable "lambda_timeout" {
  description = "Maximum execution time for the rotation Lambda."
  type        = number
  default     = 60
}

variable "lambda_memory_size" {
  description = "Memory allocated to the rotation Lambda in MB."
  type        = number
  default     = 256
}

variable "log_retention_days" {
  description = "CloudWatch Logs retention period."
  type        = number
  default     = 14
}
