resource "aws_s3_bucket" "archive" {
  provider = aws.archive

  bucket              = var.archive_bucket_name
  object_lock_enabled = true
  force_destroy       = false

  lifecycle {
    prevent_destroy = true

    precondition {
      condition     = length(var.archive_bucket_name) >= 3
      error_message = "Set a globally unique archive bucket name before deployment."
    }
  }

  tags = {
    Name        = "centralized-security-log-archive"
    DataPurpose = "CentralizedSecurityLogs"
    ProjectID   = "05-Centralized-Logging"
  }
}

resource "aws_s3_bucket_public_access_block" "archive" {
  provider = aws.archive
  bucket   = aws_s3_bucket.archive.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "archive" {
  provider = aws.archive
  bucket   = aws_s3_bucket.archive.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_versioning" "archive" {
  provider = aws.archive
  bucket   = aws_s3_bucket.archive.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_object_lock_configuration" "archive" {
  provider = aws.archive
  bucket   = aws_s3_bucket.archive.id

  rule {
    default_retention {
      mode = var.object_lock_mode
      days = var.object_lock_retention_days
    }
  }

  depends_on = [
    aws_s3_bucket_versioning.archive
  ]
}
