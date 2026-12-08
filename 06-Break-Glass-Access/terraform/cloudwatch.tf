resource "aws_cloudwatch_log_group" "cloudtrail" {
  name              = "/aws/cloudtrail/project06-breakglass"
  retention_in_days = 90

  tags = {
    Project   = "Project06"
    Purpose   = "BreakGlassAudit"
    ManagedBy = "AWSCLI"
  }
}