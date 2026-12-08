resource "aws_cloudtrail" "breakglass" {
  name                          = "project06-breakglass-trail"
  s3_bucket_name                = aws_s3_bucket.audit.id
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_log_file_validation    = true
  enable_logging                = true

  cloud_watch_logs_group_arn = "${aws_cloudwatch_log_group.cloudtrail.arn}:*"
  cloud_watch_logs_role_arn  = "arn:aws:iam::${var.aws_account_id}:role/Project06-CloudTrail-CloudWatchLogs-Role"

  event_selector {
    read_write_type           = "All"
    include_management_events = true
  }
}