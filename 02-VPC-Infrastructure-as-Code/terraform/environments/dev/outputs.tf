output "vpc_id" {
  description = "ID of the project VPC."
  value       = module.vpc.vpc_id
}

output "vpc_cidr" {
  description = "CIDR block of the project VPC."
  value       = module.vpc.vpc_cidr
}

output "subnet_ids" {
  description = "Subnet IDs keyed by subnet name."
  value       = module.vpc.subnet_ids
}

output "internet_gateway_id" {
  description = "Internet Gateway ID."
  value       = module.vpc.internet_gateway_id
}

output "nat_gateway_ids" {
  description = "NAT Gateway IDs keyed by public subnet."
  value       = module.vpc.nat_gateway_ids
}
output "route_table_ids" {
  description = "Route table IDs grouped by subnet tier."
  value       = module.vpc.route_table_ids
}

output "alb_security_group_id" {
  description = "Public ALB security group ID."
  value       = module.security.alb_security_group_id
}

output "app_security_group_id" {
  description = "Private application security group ID."
  value       = module.security.app_security_group_id
}

output "database_security_group_id" {
  description = "Database security group ID."
  value       = module.security.database_security_group_id
}

output "flow_logs_cloudwatch_log_group" {
  description = "CloudWatch Log Group for VPC Flow Logs."
  value       = module.flow_logs.cloudwatch_log_group_name
}

output "flow_logs_s3_bucket" {
  description = "S3 bucket storing VPC Flow Logs."
  value       = module.flow_logs.s3_bucket_name
}

output "flow_logs_cloudwatch_id" {
  description = "CloudWatch VPC Flow Log ID."
  value       = module.flow_logs.cloudwatch_flow_log_id
}

output "flow_logs_s3_id" {
  description = "S3 VPC Flow Log ID."
  value       = module.flow_logs.s3_flow_log_id
}
output "s3_gateway_endpoint_id" {
  description = "S3 Gateway VPC endpoint ID."
  value       = module.endpoints.s3_gateway_endpoint_id
}

output "s3_gateway_prefix_list_id" {
  description = "S3 managed prefix list ID."
  value       = module.endpoints.s3_gateway_prefix_list_id
}

output "s3_gateway_route_table_ids" {
  description = "Private route tables associated with the S3 Gateway endpoint."
  value       = module.endpoints.s3_gateway_route_table_ids
}

output "compute_instance_ids" {
  description = "Private application EC2 instance IDs."
  value       = module.compute.instance_ids
}

output "compute_private_ips" {
  description = "Private IP addresses of application EC2 instances."
  value       = module.compute.private_ips
}

output "compute_iam_role_arn" {
  description = "IAM role ARN assigned to application instances."
  value       = module.compute.iam_role_arn
}

output "compute_ami_id" {
  description = "Amazon Linux 2023 AMI used by application instances."
  value       = nonsensitive(module.compute.ami_id)
}
output "database_instance_id" {
  description = "RDS PostgreSQL instance identifier."
  value       = module.database.db_instance_id
}

output "database_endpoint" {
  description = "Private PostgreSQL endpoint."
  value       = module.database.db_endpoint
}

output "database_port" {
  description = "PostgreSQL port."
  value       = module.database.db_port
}

output "database_name" {
  description = "Initial PostgreSQL database name."
  value       = module.database.db_name
}

output "database_master_secret_arn" {
  description = "AWS-managed RDS master password secret ARN."
  value       = module.database.db_master_secret_arn
}

output "database_subnet_group" {
  description = "RDS DB subnet group."
  value       = module.database.db_subnet_group_name
}
output "alb_arn" {
  description = "Application Load Balancer ARN."
  value       = module.load_balancer.alb_arn
}

output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer."
  value       = module.load_balancer.alb_dns_name
}

output "alb_target_group_arn" {
  description = "Application target group ARN."
  value       = module.load_balancer.target_group_arn
}

output "alb_listener_arn" {
  description = "HTTP listener ARN."
  value       = module.load_balancer.listener_arn
}
