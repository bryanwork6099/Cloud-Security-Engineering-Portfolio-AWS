resource "aws_s3_bucket_policy" "archive" {
  provider = aws.archive

  bucket = aws_s3_bucket.archive.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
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
      {
        Sid    = "AllowCloudTrailManagementAccountDelivery"
        Effect = "Allow"

        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }

        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.archive.arn}/AWSLogs/${var.source_account_id}/*"

        Condition = {
          StringEquals = {
            "s3:x-amz-acl"  = "bucket-owner-full-control"
            "aws:SourceArn" = "arn:aws:cloudtrail:${var.aws_region}:${var.source_account_id}:trail/project05-organization-trail"
          }
        }
      },
      {
        Sid    = "AllowCloudTrailOrganizationDelivery"
        Effect = "Allow"

        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }

        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.archive.arn}/AWSLogs/${var.organization_id}/*"

        Condition = {
          StringEquals = {
            "s3:x-amz-acl"  = "bucket-owner-full-control"
            "aws:SourceArn" = "arn:aws:cloudtrail:${var.aws_region}:${var.source_account_id}:trail/project05-organization-trail"
          }
        }
      },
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
      {
        Sid    = "AllowConfigReplicationRole"
        Effect = "Allow"

        Principal = {
          AWS = aws_iam_role.config_replication.arn
        }

        Action = [
          "s3:ReplicateObject",
          "s3:ReplicateTags"
        ]

        Resource = "${aws_s3_bucket.archive.arn}/AWSLogs/${var.source_account_id}/Config/*"
      },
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
