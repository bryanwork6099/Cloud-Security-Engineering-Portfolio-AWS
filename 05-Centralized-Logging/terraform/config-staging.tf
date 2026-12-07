# Project 05 - AWS Config staging infrastructure.
# Source account only. This bucket must not have S3 Object Lock enabled.

resource "aws_kms_key" "config_staging" {
  description             = "KMS key for Project 05 AWS Config staging objects"
  enable_key_rotation     = true
  deletion_window_in_days = 30

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "EnableSourceAccountKeyAdministration"
        Effect = "Allow"

        Principal = {
          AWS = "arn:aws:iam::${var.source_account_id}:root"
        }

        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "AllowAWSConfigToEncryptStagingObjects"
        Effect = "Allow"

        Principal = {
          Service = "config.amazonaws.com"
        }

        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey"
        ]

        Resource = "*"

        Condition = {
          StringEquals = {
            "aws:SourceAccount" = var.source_account_id
          }

          ArnLike = {
            "aws:SourceArn" = "arn:aws:config:${var.aws_region}:${var.source_account_id}:*"
          }
        }
      }
    ]
  })

  tags = {
    Name      = "project05-config-staging-key"
    ProjectID = "05-Centralized-Logging"
    Purpose   = "AWSConfigStagingEncryption"
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_kms_alias" "config_staging" {
  name          = "alias/project05-config-staging"
  target_key_id = aws_kms_key.config_staging.key_id
}

resource "aws_s3_bucket" "config_staging" {
  bucket        = var.config_staging_bucket_name
  force_destroy = false

  lifecycle {
    prevent_destroy = true

    precondition {
      condition     = length(var.config_staging_bucket_name) >= 3
      error_message = "Set a globally unique Config staging bucket name before deployment."
    }
  }

  tags = {
    Name      = "project05-config-staging"
    ProjectID = "05-Centralized-Logging"
    Purpose   = "AWSConfigDeliveryStaging"
  }
}

resource "aws_s3_bucket_public_access_block" "config_staging" {
  bucket = aws_s3_bucket.config_staging.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "config_staging" {
  bucket = aws_s3_bucket.config_staging.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_versioning" "config_staging" {
  bucket = aws_s3_bucket.config_staging.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "config_staging" {
  bucket = aws_s3_bucket.config_staging.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.config_staging.arn
    }

    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_policy" "config_staging" {
  bucket = aws_s3_bucket.config_staging.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "AllowAWSConfigBucketAclCheck"
        Effect = "Allow"

        Principal = {
          Service = "config.amazonaws.com"
        }

        Action   = "s3:GetBucketAcl"
        Resource = aws_s3_bucket.config_staging.arn

        Condition = {
          StringEquals = {
            "aws:SourceAccount" = var.source_account_id
          }

          ArnLike = {
            "aws:SourceArn" = "arn:aws:config:${var.aws_region}:${var.source_account_id}:*"
          }
        }
      },
      {
        Sid    = "AllowAWSConfigBucketList"
        Effect = "Allow"

        Principal = {
          Service = "config.amazonaws.com"
        }

        Action   = "s3:ListBucket"
        Resource = aws_s3_bucket.config_staging.arn

        Condition = {
          StringEquals = {
            "aws:SourceAccount" = var.source_account_id
          }

          ArnLike = {
            "aws:SourceArn" = "arn:aws:config:${var.aws_region}:${var.source_account_id}:*"
          }
        }
      },
      {
        Sid    = "AllowAWSConfigDelivery"
        Effect = "Allow"

        Principal = {
          Service = "config.amazonaws.com"
        }

        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.config_staging.arn}/AWSLogs/${var.source_account_id}/Config/*"

        Condition = {
          StringEquals = {
            "aws:SourceAccount" = var.source_account_id
            "s3:x-amz-acl"      = "bucket-owner-full-control"
          }

          ArnLike = {
            "aws:SourceArn" = "arn:aws:config:${var.aws_region}:${var.source_account_id}:*"
          }
        }
      },
      {
        Sid       = "DenyInsecureTransport"
        Effect    = "Deny"
        Principal = "*"

        Action = "s3:*"

        Resource = [
          aws_s3_bucket.config_staging.arn,
          "${aws_s3_bucket.config_staging.arn}/*"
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
    aws_s3_bucket_public_access_block.config_staging,
    aws_s3_bucket_ownership_controls.config_staging
  ]
}

# AWS Config recorder.
resource "aws_config_configuration_recorder" "project05" {
  name     = "project05-configuration-recorder"
  role_arn = aws_iam_role.config_recorder.arn

  recording_group {
    all_supported                 = true
    include_global_resource_types = true
  }
}

# AWS Config delivery channel.
resource "aws_config_delivery_channel" "project05" {
  name           = "default"
  s3_bucket_name = aws_s3_bucket.config_staging.bucket
  s3_kms_key_arn = aws_kms_key.config_staging.arn

  depends_on = [
    aws_config_configuration_recorder.project05,
    aws_s3_bucket_policy.config_staging,
    aws_s3_bucket_server_side_encryption_configuration.config_staging
  ]
}

# Recording starts only after the delivery channel exists.
resource "aws_config_configuration_recorder_status" "project05" {
  name       = aws_config_configuration_recorder.project05.name
  is_enabled = true

  depends_on = [
    aws_config_delivery_channel.project05
  ]
}
