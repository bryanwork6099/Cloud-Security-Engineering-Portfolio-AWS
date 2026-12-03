variable "vpc_id" {
  description = "VPC ID where Flow Logs will capture traffic."
  type        = string
}

variable "project_name" {
  description = "Project identifier."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "cloudwatch_retention_days" {
  description = "CloudWatch log retention in days."
  type        = number
  default     = 14
}

variable "s3_retention_days" {
  description = "S3 Flow Logs expiration period in days."
  type        = number
  default     = 90
}

variable "common_tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}