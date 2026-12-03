variable "project_name" {
  description = "Project identifier."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "vpc_cidr" {
  description = "VPC IPv4 CIDR block."
  type        = string
}

variable "subnets" {
  description = "Subnet definitions."

  type = map(object({
    cidr_block        = string
    availability_zone = string
    tier              = string
  }))

  validation {
    condition = alltrue([
      for subnet in values(var.subnets) :
      contains(["public", "app", "data"], subnet.tier)
    ])
    error_message = "Subnet tier must be public, app, or data."
  }
}

variable "common_tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}