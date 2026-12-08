resource "aws_iam_role" "emergency" {
  name                 = "Project06-BreakGlass-Emergency-Role"
  description          = "Project06 emergency administrative access role requiring MFA"
  max_session_duration = 3600

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowInnoBryanWithMFA"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${var.aws_account_id}:user/${var.iam_username}"
        }
        Action = "sts:AssumeRole"
        Condition = {
          Bool = {
            "aws:MultiFactorAuthPresent" = "true"
          }
        }
      }
    ]
  })

  tags = {
    Project   = "Project06"
    Purpose   = "BreakGlassEmergencyAccess"
    ManagedBy = "AWSCLI"
  }
}

resource "aws_iam_role_policy_attachment" "emergency_admin" {
  role       = aws_iam_role.emergency.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_iam_role" "cloudtrail_delivery" {
  name                 = "Project06-CloudTrail-CloudWatchLogs-Role"
  description          = "Dedicated CloudTrail delivery role for Project 06 Break-Glass auditing"
  max_session_duration = 3600

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudTrailForProject06Only"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = var.aws_account_id
            "aws:SourceArn"     = "arn:aws:cloudtrail:${var.aws_region}:${var.aws_account_id}:trail/project06-breakglass-trail"
          }
        }
      }
    ]
  })

  tags = {
    Project   = "Project06"
    Purpose   = "BreakGlassAudit"
    ManagedBy = "AWSCLI"
  }
}

resource "aws_iam_policy" "cloudtrail_delivery" {
  name        = "Project06-CloudTrail-CloudWatchLogs-Policy"
  description = "Least-privilege CloudWatch Logs delivery permissions for Project 06"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "CreateProject06CloudTrailLogStreams"
        Effect   = "Allow"
        Action   = "logs:CreateLogStream"
        Resource = "arn:aws:logs:${var.aws_region}:${var.aws_account_id}:log-group:/aws/cloudtrail/project06-breakglass:log-stream:*"
      },
      {
        Sid      = "WriteProject06CloudTrailEvents"
        Effect   = "Allow"
        Action   = "logs:PutLogEvents"
        Resource = "arn:aws:logs:${var.aws_region}:${var.aws_account_id}:log-group:/aws/cloudtrail/project06-breakglass:log-stream:*"
      }
    ]
  })

  tags = {
    Project = "Project06"
    Purpose = "BreakGlassAudit"
  }
}

resource "aws_iam_role_policy_attachment" "cloudtrail_delivery" {
  role       = aws_iam_role.cloudtrail_delivery.name
  policy_arn = aws_iam_policy.cloudtrail_delivery.arn
}