resource "aws_kms_key" "archive" {
  provider = aws.archive

  description             = "KMS key for Project 05 centralized security log archive"
  enable_key_rotation     = true
  deletion_window_in_days = 30

  policy = jsonencode({
    Version = "2012-10-17"
    Id      = "project05-centralized-log-archive-key-policy"

    Statement = [
      {
        Sid    = "EnableArchiveAccountKeyAdministration"
        Effect = "Allow"

        Principal = {
          AWS = "arn:aws:iam::${var.archive_account_id}:root"
        }

        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "AllowCloudTrailEncryptOrganizationLogs"
        Effect = "Allow"

        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }

        Action   = "kms:GenerateDataKey*"
        Resource = "*"

        Condition = {
          StringEquals = {
            "aws:SourceArn" = "arn:aws:cloudtrail:${var.aws_region}:${var.source_account_id}:trail/project05-organization-trail"
          }

          StringLike = {
            "kms:EncryptionContext:aws:cloudtrail:arn" = [
              "arn:aws:cloudtrail:*:${var.source_account_id}:trail/*",
              "arn:aws:cloudtrail:*:${var.archive_account_id}:trail/*"
            ]
          }
        }
      },
      {
        Sid    = "AllowCloudTrailDecryptOrganizationLogs"
        Effect = "Allow"

        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }

        Action   = "kms:Decrypt"
        Resource = "*"
      },
      {
        Sid    = "AllowCloudTrailDescribeArchiveKey"
        Effect = "Allow"

        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }

        Action   = "kms:DescribeKey"
        Resource = "*"

        Condition = {
          StringEquals = {
            "aws:SourceArn" = "arn:aws:cloudtrail:${var.aws_region}:${var.source_account_id}:trail/project05-organization-trail"
          }
        }
      },
      {
        Sid    = "AllowVPCFlowLogsDeliveryEncryption"
        Effect = "Allow"

        Principal = {
          Service = "delivery.logs.amazonaws.com"
        }

        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ]

        Resource = "*"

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
        Sid    = "AllowProject05SecurityReaderDecryptThroughS3"
        Effect = "Allow"

        Principal = {
          AWS = "arn:aws:iam::${var.archive_account_id}:role/Project05-LogArchiveReadRole"
        }

        Action   = "kms:Decrypt"
        Resource = "*"

        Condition = {
          StringEquals = {
            "kms:ViaService"                   = "s3.${var.aws_region}.amazonaws.com"
            "kms:EncryptionContext:aws:s3:arn" = aws_s3_bucket.archive.arn
          }
        }
      },
      {
        Sid    = "AllowConfigReplicationRoleEncryptAndBucketKeyDecrypt"
        Effect = "Allow"

        Principal = {
          AWS = aws_iam_role.config_replication.arn
        }

        Action = [
          "kms:Encrypt",
          "kms:Decrypt"
        ]

        Resource = "*"

        Condition = {
          StringEquals = {
            "kms:ViaService" = "s3.${var.aws_region}.amazonaws.com"
          }

          StringLike = {
            "kms:EncryptionContext:aws:s3:arn" = aws_s3_bucket.archive.arn
          }
        }
      }
    ]
  })

  tags = {
    Name        = "centralized-log-archive-key"
    DataPurpose = "CentralizedSecurityLogs"
    ProjectID   = "05-Centralized-Logging"
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_kms_alias" "archive" {
  provider = aws.archive

  name          = "alias/project05-centralized-log-archive"
  target_key_id = aws_kms_key.archive.key_id
}

resource "aws_s3_bucket_server_side_encryption_configuration" "archive" {
  provider = aws.archive
  bucket   = aws_s3_bucket.archive.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.archive.arn
    }

    bucket_key_enabled = true
  }
}
