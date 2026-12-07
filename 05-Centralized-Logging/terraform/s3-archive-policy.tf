resource "aws_s3_bucket_policy" "archive" {
  provider = aws.archive

  bucket = aws_s3_bucket.archive.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      # CloudTrail: validate the archive bucket.
      {
        Sid    = "AllowCloudTrailBucketAclCheck"
        Effect = "Allow"

        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }

        Action   = "s3:GetBucketAcl"
        Resource = aws_s3_bucket.archive.arn

        Condition = {
          StringEquals = {
            "aws:SourceArn" = "arn:aws:cloudtrail:${var.aws_region}:${var.source_account_id}:trail/project05-organization-trail"
          }
        }
      },

      # CloudTrail: allow management-account trail delivery.
      {
        Sid    = "AllowCloudTrailManagementAccountDelivery"
        Effect = "Allow"

        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }

        Action = "s3:PutObject"

        Resource = "${aws_s3_bucket.archive.arn}/AWSLogs/${var.source_account_id}/*"

        Condition = {
          StringEquals = {
            "s3:x-amz-acl"  = "bucket-owner-full-control"
            "aws:SourceArn" = "arn:aws:cloudtrail:${var.aws_region}:${var.source_account_id}:trail/project05-organization-trail"
          }
        }
      },

      # CloudTrail: allow organization-wide log delivery.
      {
        Sid    = "AllowCloudTrailOrganizationDelivery"
        Effect = "Allow"

        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }

        Action = "s3:PutObject"

        Resource = "${aws_s3_bucket.archive.arn}/AWSLogs/${var.organization_id}/*"

        Condition = {
          StringEquals = {
            "s3:x-amz-acl"  = "bucket-owner-full-control"
            "aws:SourceArn" = "arn:aws:cloudtrail:${var.aws_region}:${var.source_account_id}:trail/project05-organization-trail"
          }
        }
      },

      # VPC Flow Logs: write log objects for the source account.
      {
        Sid    = "AllowVPCFlowLogsDelivery"
        Effect = "Allow"

        Principal = {
          Service = "delivery.logs.amazonaws.com"
        }

        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.archive.arn}/AWSLogs/${var.source_account_id}/*"

        Condition = {
          StringEquals = {
            "aws:SourceAccount" = var.source_account_id
            "s3:x-amz-acl"      = "bucket-owner-full-control"
          }

          ArnLike = {
            "aws:SourceArn" = "arn:aws:logs:${var.aws_region}:${var.source_account_id}:*"
          }
        }
      },

      # VPC Flow Logs: bucket ACL validation.
      {
        Sid    = "AllowVPCFlowLogsBucketAclCheck"
        Effect = "Allow"

        Principal = {
          Service = "delivery.logs.amazonaws.com"
        }

        Action   = "s3:GetBucketAcl"
        Resource = aws_s3_bucket.archive.arn

        Condition = {
          StringEquals = {
            "aws:SourceAccount" = var.source_account_id
          }

          ArnLike = {
            "aws:SourceArn" = "arn:aws:logs:${var.aws_region}:${var.source_account_id}:*"
          }
        }
      },

      # AWS Config recorder role: cross-account bucket existence check.
      {
        Sid    = "AllowConfigRecorderRoleBucketList"
        Effect = "Allow"

        Principal = {
          AWS = "arn:aws:iam::${var.source_account_id}:role/${var.config_recorder_role_name}"
        }

        Action   = "s3:ListBucket"
        Resource = aws_s3_bucket.archive.arn
      },
      # AWS Config: bucket ACL validation.
      {
        Sid    = "AllowAWSConfigBucketAclCheck"
        Effect = "Allow"

        Principal = {
          Service = "config.amazonaws.com"
        }

        Action   = "s3:GetBucketAcl"
        Resource = aws_s3_bucket.archive.arn

        Condition = {
          StringEquals = {
            "aws:SourceAccount" = var.source_account_id
          }

          ArnLike = {
            "aws:SourceArn" = "arn:aws:config:${var.aws_region}:${var.source_account_id}:"
          }
        }
      },

      # AWS Config: bucket existence/location validation.
      {
        Sid    = "AllowAWSConfigBucketList"
        Effect = "Allow"

        Principal = {
          Service = "config.amazonaws.com"
        }

        Action   = "s3:ListBucket"
        Resource = aws_s3_bucket.archive.arn

        Condition = {
          StringEquals = {
            "aws:SourceAccount" = var.source_account_id
          }

          ArnLike = {
            "aws:SourceArn" = "arn:aws:config:${var.aws_region}:${var.source_account_id}:"
          }
        }
      },

      # AWS Config: write configuration history and snapshots.
      {
        Sid    = "AllowAWSConfigDelivery"
        Effect = "Allow"

        Principal = {
          Service = "config.amazonaws.com"
        }

        Action = "s3:PutObject"

        Resource = "${aws_s3_bucket.archive.arn}/AWSLogs/${var.source_account_id}/Config/*"

        Condition = {
          StringEquals = {
            "aws:SourceAccount" = var.source_account_id
            "s3:x-amz-acl"      = "bucket-owner-full-control"
          }

          ArnLike = {
            "aws:SourceArn" = "arn:aws:config:${var.aws_region}:${var.source_account_id}:"
          }
        }
      },

      # Prevent all non-TLS access to the archive bucket.
      {
        Sid       = "DenyInsecureTransport"
        Effect    = "Deny"
        Principal = "*"

        Action = "s3:*"

        Resource = [
          aws_s3_bucket.archive.arn,
          "${aws_s3_bucket.archive.arn}/*"
        ]

        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      }
    ]
  })

  depends_on = [
    aws_s3_bucket_public_access_block.archive,
    aws_s3_bucket_ownership_controls.archive
  ]
}
