# Source-account AWS Config recorder role.
resource "aws_iam_role" "config_recorder" {
  name = var.config_recorder_role_name

  description = "Dedicated AWS Config recorder role for Project 05 centralized logging."

  assume_role_policy = file("${path.module}/../iam/config-recorder-trust.json")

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

# Minimum cross-account permission for AWS Config HeadBucket validation.
resource "aws_iam_role_policy" "config_recorder_archive_bucket" {
  name = "Project05-ConfigArchiveBucketCheck"
  role = aws_iam_role.config_recorder.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid      = "CheckCentralizedArchiveBucket"
        Effect   = "Allow"
        Action   = "s3:ListBucket"
        Resource = aws_s3_bucket.archive.arn
      }
    ]
  })
}
