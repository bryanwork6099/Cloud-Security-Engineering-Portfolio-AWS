variable "aws_region" {
  description = "AWS region for Project 06 resources."
  type        = string
  default     = "ap-southeast-1"
}

variable "aws_account_id" {
  description = "Expected AWS account ID for Project 06."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.aws_account_id))
    error_message = "aws_account_id must be a 12-digit AWS account ID."
  }
}

variable "iam_username" {
  description = "Existing IAM user authorized to assume the emergency role."
  type        = string

  validation {
    condition     = length(trimspace(var.iam_username)) > 0
    error_message = "iam_username must not be empty."
  }
}

variable "project_name" {
  description = "Portfolio project identifier."
  type        = string
  default     = "06-Break-Glass-Access"
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  default     = "portfolio"
}