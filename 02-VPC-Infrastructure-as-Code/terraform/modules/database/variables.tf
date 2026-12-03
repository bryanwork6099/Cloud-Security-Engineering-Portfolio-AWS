variable "project_name" {
  description = "Project identifier used in resource names."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "subnet_ids" {
  description = "Private isolated subnet IDs for the RDS DB subnet group."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "At least two subnet IDs in different Availability Zones are required."
  }
}

variable "database_security_group_id" {
  description = "Existing security group controlling database access."
  type        = string
}

variable "instance_class" {
  description = "RDS database instance class."
  type        = string
  default     = "db.t3.micro"
}

variable "database_name" {
  description = "Initial PostgreSQL database name."
  type        = string
  default     = "portfolioapp"
}

variable "master_username" {
  description = "RDS master username. The password is generated and managed by AWS."
  type        = string
  default     = "portfolio_admin"
}

variable "common_tags" {
  description = "Common tags applied to database resources."
  type        = map(string)
  default     = {}
}