locals {
  project06_metric_namespace = "Project06/BreakGlass"

  project06_alarm_definitions = {
    cloudtrail = {
      name        = "Project06-CloudTrail-Configuration-Changes"
      metric_name = "CloudTrailConfigurationChanges"
      description = "Detects changes to CloudTrail configuration and logging state."
    }
    console = {
      name        = "Project06-Console-Login-Failures"
      metric_name = "ConsoleLoginFailures"
      description = "Detects failed AWS Console authentication attempts recorded by Project06 CloudTrail."
    }
    iam = {
      name        = "Project06-IAM-Policy-Changes"
      metric_name = "IAMPolicyChanges"
      description = "Detects IAM policy changes recorded by the Project06 CloudTrail trail."
    }
  }
}

resource "aws_cloudwatch_log_metric_filter" "cloudtrail_configuration" {
  name           = "Project06-CloudTrail-Configuration-Changes"
  log_group_name = aws_cloudwatch_log_group.cloudtrail.name

  pattern = "{ ($.eventSource = cloudtrail.amazonaws.com) && ($.eventName = CreateTrail || $.eventName = UpdateTrail || $.eventName = DeleteTrail || $.eventName = StartLogging || $.eventName = StopLogging || $.eventName = PutEventSelectors) }"

  metric_transformation {
    name          = "CloudTrailConfigurationChanges"
    namespace     = local.project06_metric_namespace
    value         = "1"
    default_value = 0
  }
}

resource "aws_cloudwatch_log_metric_filter" "console_login_failures" {
  name           = "Project06-Console-Login-Failures"
  log_group_name = aws_cloudwatch_log_group.cloudtrail.name

  pattern = "{ ($.eventSource = signin.amazonaws.com) && ($.eventName = ConsoleLogin) && ($.responseElements.ConsoleLogin = Failure) }"

  metric_transformation {
    name          = "ConsoleLoginFailures"
    namespace     = local.project06_metric_namespace
    value         = "1"
    default_value = 0
  }
}

resource "aws_cloudwatch_log_metric_filter" "iam_policy_changes" {
  name           = "Project06-IAM-Policy-Changes"
  log_group_name = aws_cloudwatch_log_group.cloudtrail.name

  pattern = "{ ($.eventSource = iam.amazonaws.com) && ($.eventName = AttachUserPolicy || $.eventName = AttachRolePolicy || $.eventName = PutUserPolicy || $.eventName = PutRolePolicy || $.eventName = DetachUserPolicy || $.eventName = DetachRolePolicy || $.eventName = DeleteUserPolicy || $.eventName = DeleteRolePolicy || $.eventName = CreatePolicy || $.eventName = DeletePolicy || $.eventName = CreatePolicyVersion || $.eventName = SetDefaultPolicyVersion) }"

  metric_transformation {
    name          = "IAMPolicyChanges"
    namespace     = local.project06_metric_namespace
    value         = "1"
    default_value = 0
  }
}

resource "aws_sns_topic" "alerts" {
  name         = "Project06-BreakGlass-Alerts"
  display_name = "Project06-BreakGlass-Alerts"

  tags = {
    Project = "Project06"
    Purpose = "BreakGlassAudit"
  }
}

resource "aws_cloudwatch_metric_alarm" "project06" {
  for_each = local.project06_alarm_definitions

  alarm_name          = each.value.name
  alarm_description   = each.value.description
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  metric_name         = each.value.metric_name
  namespace           = local.project06_metric_namespace
  period              = 300
  statistic           = "Sum"
  threshold           = 1
  treat_missing_data  = "notBreaching"

  alarm_actions = [aws_sns_topic.alerts.arn]
}