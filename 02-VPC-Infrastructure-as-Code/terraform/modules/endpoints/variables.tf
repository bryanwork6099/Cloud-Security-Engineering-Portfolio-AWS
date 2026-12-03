variable "vpc_id" {
  description = "VPC where the endpoint will be created."
  type        = string
}

variable "route_table_ids" {
  description = "Private route tables associated with the S3 Gateway endpoint."
  type        = list(string)
}

variable "project_name" {
  description = "Project name used for resource tags."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "common_tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}