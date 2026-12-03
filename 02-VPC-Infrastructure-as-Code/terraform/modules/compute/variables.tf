variable "project_name" {
  description = "Project identifier."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "instances" {
  description = "Application instance names mapped to private subnet IDs."
  type        = map(string)
}

variable "app_security_group_id" {
  description = "Existing application security group."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "root_volume_size" {
  description = "Encrypted root EBS volume size in GiB."
  type        = number
  default     = 8
}

variable "common_tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}