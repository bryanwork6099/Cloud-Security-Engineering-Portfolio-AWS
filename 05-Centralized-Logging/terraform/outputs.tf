output "archive_bucket_name" {
  description = "Name of the centralized log archive bucket."
  value       = aws_s3_bucket.archive.id
}

output "archive_bucket_arn" {
  description = "ARN of the centralized log archive bucket."
  value       = aws_s3_bucket.archive.arn
}

output "archive_kms_key_arn" {
  description = "ARN of the customer-managed KMS key."
  value       = aws_kms_key.archive.arn
}

output "archive_kms_alias" {
  description = "Alias of the archive KMS key."
  value       = aws_kms_alias.archive.name
}

output "object_lock_retention_days" {
  description = "Configured default Object Lock retention in days."
  value       = var.object_lock_retention_days
}

output "object_lock_mode" {
  description = "Configured default Object Lock retention mode."
  value       = var.object_lock_mode
}
