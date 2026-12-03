variable "project_name" {
  description = "Project identifier."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "vpc_id" {
  description = "VPC hosting the application."
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for the load balancer."
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "Existing ALB security group ID."
  type        = string
}

variable "target_instance_ids" {
  description = "Private EC2 instance IDs registered with the target group."
  type        = map(string)
}

variable "common_tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}
