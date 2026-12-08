import {
  to = aws_s3_bucket.audit
  id = "project06-breakglass-audit-${var.aws_account_id}"
}

import {
  to = aws_s3_bucket_versioning.audit
  id = "project06-breakglass-audit-${var.aws_account_id}"
}

import {
  to = aws_s3_bucket_server_side_encryption_configuration.audit
  id = "project06-breakglass-audit-${var.aws_account_id}"
}

import {
  to = aws_s3_bucket_public_access_block.audit
  id = "project06-breakglass-audit-${var.aws_account_id}"
}

import {
  to = aws_s3_bucket_policy.audit
  id = "project06-breakglass-audit-${var.aws_account_id}"
}

import {
  to = aws_cloudwatch_log_group.cloudtrail
  id = "/aws/cloudtrail/project06-breakglass"
}

import {
  to = aws_cloudtrail.breakglass
  id = "arn:aws:cloudtrail:${var.aws_region}:${var.aws_account_id}:trail/project06-breakglass-trail"
}

import {
  to = aws_iam_role.emergency
  id = "Project06-BreakGlass-Emergency-Role"
}

import {
  to = aws_iam_role_policy_attachment.emergency_admin
  id = "Project06-BreakGlass-Emergency-Role/arn:aws:iam::aws:policy/AdministratorAccess"
}

import {
  to = aws_iam_role.cloudtrail_delivery
  id = "Project06-CloudTrail-CloudWatchLogs-Role"
}

import {
  to = aws_iam_policy.cloudtrail_delivery
  id = "arn:aws:iam::${var.aws_account_id}:policy/Project06-CloudTrail-CloudWatchLogs-Policy"
}

import {
  to = aws_iam_role_policy_attachment.cloudtrail_delivery
  id = "Project06-CloudTrail-CloudWatchLogs-Role/arn:aws:iam::${var.aws_account_id}:policy/Project06-CloudTrail-CloudWatchLogs-Policy"
}

import {
  to = aws_cloudwatch_log_metric_filter.cloudtrail_configuration
  id = "/aws/cloudtrail/project06-breakglass:Project06-CloudTrail-Configuration-Changes"
}

import {
  to = aws_cloudwatch_log_metric_filter.console_login_failures
  id = "/aws/cloudtrail/project06-breakglass:Project06-Console-Login-Failures"
}

import {
  to = aws_cloudwatch_log_metric_filter.iam_policy_changes
  id = "/aws/cloudtrail/project06-breakglass:Project06-IAM-Policy-Changes"
}

import {
  to = aws_sns_topic.alerts
  id = "arn:aws:sns:${var.aws_region}:${var.aws_account_id}:Project06-BreakGlass-Alerts"
}

import {
  to = aws_cloudwatch_metric_alarm.project06["cloudtrail"]
  id = "Project06-CloudTrail-Configuration-Changes"
}

import {
  to = aws_cloudwatch_metric_alarm.project06["console"]
  id = "Project06-Console-Login-Failures"
}

import {
  to = aws_cloudwatch_metric_alarm.project06["iam"]
  id = "Project06-IAM-Policy-Changes"
}