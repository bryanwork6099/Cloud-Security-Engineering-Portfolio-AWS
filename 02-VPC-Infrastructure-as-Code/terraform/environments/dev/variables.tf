variable "aws_region" {
  description = "AWS deployment region."
  type        = string
}

variable "project_name" {
  description = "Project identifier used in resource names."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string
}

variable "subnets" {
  description = "Subnet definitions for the two-AZ architecture."

  type = map(object({
    cidr_block        = string
    availability_zone = string
    tier              = string
  }))
}

variable "common_tags" {
  description = "Tags applied to project resources."
  type        = map(string)
  default     = {}
}