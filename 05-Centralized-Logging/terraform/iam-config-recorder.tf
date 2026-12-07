# Source-account AWS Config recorder role.
resource "aws_iam_role" "config_recorder" {
  name = var.config_recorder_role_name

  description = "Dedicated AWS Config recorder role for Project 05 centralized logging."

  assume_role_policy = templatefile("${path.module}/../iam/config-recorder-trust.json", { source_account_id = var.source_account_id, aws_region = var.aws_region })

  tags = {
    Name      = var.config_recorder_role_name
    ProjectID = "05-Centralized-Logging"
    Purpose   = "AWSConfigRecording"
  }
}

# AWS-managed permissions required for AWS Config resource recording.
resource "aws_iam_role_policy_attachment" "config_recorder_managed" {
  role       = aws_iam_role.config_recorder.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWS_ConfigRole"
}

# Minimum permission for AWS Config to check the staging bucket.
resource "aws_iam_role_policy" "config_recorder_staging_bucket" {
  name = "Project05-ConfigStagingBucketCheck"
  role = aws_iam_role.config_recorder.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid      = "CheckConfigStagingBucket"
        Effect   = "Allow"
        Action   = "s3:ListBucket"
        Resource = aws_s3_bucket.config_staging.arn
      }
    ]
  })
}
