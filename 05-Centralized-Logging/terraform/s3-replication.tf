# Project 05 - Same-region, cross-account S3 replication.
# Replicates AWS Config staging objects into the protected archive.

resource "aws_iam_role" "config_replication" {
  name        = "Project05-S3ReplicationRole"
  description = "Allows S3 to replicate AWS Config staging objects into the central archive."

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "AllowS3ReplicationService"
        Effect = "Allow"

        Principal = {
          Service = "s3.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name      = "Project05-S3ReplicationRole"
    ProjectID = "05-Centralized-Logging"
    Purpose   = "CrossAccountS3Replication"
  }
}

resource "aws_iam_role_policy" "config_replication" {
  name = "Project05-ConfigS3Replication"
  role = aws_iam_role.config_replication.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "ReadStagingBucketReplicationConfiguration"
        Effect = "Allow"

        Action = [
          "s3:GetReplicationConfiguration",
          "s3:ListBucket"
        ]

        Resource = aws_s3_bucket.config_staging.arn
      },
      {
        Sid    = "ReadStagingObjectVersions"
        Effect = "Allow"

        Action = [
          "s3:GetObjectVersionForReplication",
          "s3:GetObjectVersionTagging"
        ]

        Resource = "${aws_s3_bucket.config_staging.arn}/*"
      },
      {
        Sid    = "WriteReplicasToArchive"
        Effect = "Allow"

        Action = [
          "s3:ReplicateObject",
          "s3:ReplicateTags"
        ]

        Resource = "${aws_s3_bucket.archive.arn}/AWSLogs/${var.source_account_id}/Config/*"
      },
      {
        Sid    = "DecryptStagingObjects"
        Effect = "Allow"

        Action = [
          "kms:Decrypt"
        ]

        Resource = aws_kms_key.config_staging.arn

        Condition = {
          StringEquals = {
            "kms:ViaService" = "s3.${var.aws_region}.amazonaws.com"
          }

          StringLike = {
            "kms:EncryptionContext:aws:s3:arn" = aws_s3_bucket.config_staging.arn
          }
        }
      },
      {
        Sid    = "EncryptArchiveReplicasAndVerifyBucketKey"
        Effect = "Allow"

        Action = [
          "kms:Encrypt",
          "kms:Decrypt"
        ]

        Resource = aws_kms_key.archive.arn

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
}

resource "aws_s3_bucket_replication_configuration" "config_staging" {
  bucket = aws_s3_bucket.config_staging.id
  role   = aws_iam_role.config_replication.arn

  rule {
    id     = "Project05-ConfigToCentralArchive"
    status = "Enabled"

    filter {
      prefix = "AWSLogs/${var.source_account_id}/Config/"
    }

    delete_marker_replication {
      status = "Disabled"
    }

    destination {
      bucket        = aws_s3_bucket.archive.arn
      storage_class = "STANDARD"

      encryption_configuration {
        replica_kms_key_id = aws_kms_key.archive.arn
      }
    }

    source_selection_criteria {
      sse_kms_encrypted_objects {
        status = "Enabled"
      }
    }
  }

  depends_on = [
    aws_s3_bucket_versioning.config_staging,
    aws_s3_bucket_versioning.archive,
    aws_iam_role_policy.config_replication
  ]
}
