variable "aws_region" {
  description = "AWS deployment region for Project 05."
  type        = string
  default     = "ap-southeast-1"
}

variable "source_account_id" {
  description = "AWS management/source account ID."
  type        = string
}

variable "archive_account_id" {
  description = "AWS log archive account ID."
  type        = string
}

variable "archive_role_name" {
  description = "Dedicated IAM role for Project 05 in the archive account."
  type        = string
  default     = "Project05-CentralizedLoggingRole"
}

variable "archive_external_id" {
  description = "Unique ExternalId used for Project 05 cross-account role assumption."
  type        = string
  sensitive   = true
}

variable "archive_bucket_name" {
  description = "Globally unique name for the centralized log archive bucket."
  type        = string
  default     = ""
}

variable "object_lock_retention_days" {
  description = "Default S3 Object Lock retention period in days."
  type        = number
  default     = 30

  validation {
    condition     = var.object_lock_retention_days >= 1
    error_message = "Object Lock retention must be at least one day."
  }
}

variable "object_lock_mode" {
  description = "S3 Object Lock retention mode."
  type        = string
  default     = "GOVERNANCE"

  validation {
    condition     = contains(["GOVERNANCE", "COMPLIANCE"], var.object_lock_mode)
    error_message = "Object Lock mode must be GOVERNANCE or COMPLIANCE."
  }
}

variable "enable_cross_region_replication" {
  description = "Whether to enable cross-region replication."
  type        = bool
  default     = false
}

variable "organization_id" {
  description = "AWS Organizations ID used to scope organization CloudTrail delivery."
  type        = string
}

variable "config_recorder_role_name" {
  description = "Name of the source-account AWS Config recorder IAM role."
  type        = string
  default     = "Project05-ConfigRecorderRole"
}

variable "config_staging_bucket_name" {
  description = "Globally unique name for the source-account AWS Config staging bucket. Leave empty until deployment is approved."
  type        = string
  default     = ""
}
