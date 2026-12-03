output "db_instance_id" {
  description = "RDS database instance identifier."
  value       = aws_db_instance.this.identifier
}

output "db_instance_arn" {
  description = "RDS database instance ARN."
  value       = aws_db_instance.this.arn
}

output "db_endpoint" {
  description = "Private PostgreSQL connection endpoint."
  value       = aws_db_instance.this.endpoint
}

output "db_address" {
  description = "Private DNS address of the PostgreSQL instance."
  value       = aws_db_instance.this.address
}

output "db_port" {
  description = "PostgreSQL listener port."
  value       = aws_db_instance.this.port
}

output "db_name" {
  description = "Initial PostgreSQL database name."
  value       = aws_db_instance.this.db_name
}

output "db_master_username" {
  description = "RDS master username."
  value       = aws_db_instance.this.username
}

output "db_master_secret_arn" {
  description = "ARN of the AWS-managed Secrets Manager master password secret."
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}

output "db_subnet_group_name" {
  description = "RDS DB subnet group name."
  value       = aws_db_subnet_group.this.name
}