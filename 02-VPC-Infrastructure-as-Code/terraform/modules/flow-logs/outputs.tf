output "cloudwatch_log_group_name" {
  description = "CloudWatch Log Group receiving VPC Flow Logs."
  value       = aws_cloudwatch_log_group.vpc_flow_logs.name
}

output "cloudwatch_flow_log_id" {
  description = "CloudWatch VPC Flow Log ID."
  value       = aws_flow_log.cloudwatch.id
}

output "s3_flow_log_id" {
  description = "S3 VPC Flow Log ID."
  value       = aws_flow_log.s3.id
}

output "s3_bucket_name" {
  description = "Private S3 bucket storing VPC Flow Logs."
  value       = aws_s3_bucket.flow_logs.id
}

output "cloudwatch_iam_role_arn" {
  description = "IAM role used by VPC Flow Logs to publish to CloudWatch."
  value       = aws_iam_role.flow_logs_cloudwatch.arn
}