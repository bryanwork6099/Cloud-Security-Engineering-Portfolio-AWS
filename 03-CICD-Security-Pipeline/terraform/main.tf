terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-southeast-1"
}

# ---------------------------------------------------------
# KMS KEY FOR ARTIFACT BUCKET ENCRYPTION
# ---------------------------------------------------------

data "aws_caller_identity" "kms_account" {}

data "aws_iam_policy_document" "artifacts_kms" {
  # The account-root principal is the standard KMS key-administration
  # recovery path and enables IAM-based delegation for this key.
  # The policy is attached to this specific key, not all account keys.
  # checkov:skip=CKV_AWS_109:Standard KMS account-root key administration policy retained for recoverability
  # checkov:skip=CKV_AWS_111:Standard KMS account-root key administration policy retained for recoverability
  # checkov:skip=CKV_AWS_356:Wildcard resource is standard in a key policy attached to this specific KMS key

  statement {
    sid    = "EnableAccountRootKeyAdministration"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.kms_account.account_id}:root"]
    }

    actions   = ["kms:*"]
    resources = ["*"]
  }
}

resource "aws_kms_key" "artifacts" {
  description             = "KMS key for CI/CD security pipeline artifacts"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  policy                  = data.aws_iam_policy_document.artifacts_kms.json

  tags = {
    Project     = "CI-CD-Security-Pipeline"
    Environment = "Security-Demo"
  }
}

resource "aws_kms_alias" "artifacts" {
  name          = "alias/cicd-security-artifacts"
  target_key_id = aws_kms_key.artifacts.key_id
}

# ---------------------------------------------------------
# ARTIFACT BUCKET
# ---------------------------------------------------------

resource "aws_s3_bucket" "secure_artifacts" {
  # No event-driven consumer is included in this demonstration.
  # checkov:skip=CKV2_AWS_62:No event-driven consumer is in scope for the artifact bucket
  # Cross-region disaster recovery is outside the single-region demo scope.
  # checkov:skip=CKV_AWS_144:Cross-region replication is deferred to avoid additional regional infrastructure and storage costs
  bucket_prefix = "cicd-secure-artifacts-"

  tags = {
    Project     = "CI-CD-Security-Pipeline"
    Environment = "Security-Demo"
  }
}

resource "aws_s3_bucket_versioning" "secure_artifacts" {
  bucket = aws_s3_bucket.secure_artifacts.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "secure_artifacts" {
  bucket = aws_s3_bucket.secure_artifacts.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.artifacts.arn
    }

    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_public_access_block" "secure_artifacts" {
  bucket = aws_s3_bucket.secure_artifacts.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ---------------------------------------------------------
# ARTIFACT LIFECYCLE
# ---------------------------------------------------------

resource "aws_s3_bucket_lifecycle_configuration" "secure_artifacts" {
  bucket = aws_s3_bucket.secure_artifacts.id

  rule {
    id     = "artifact-retention"
    status = "Enabled"

    filter {}

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }

    expiration {
      days = 365
    }

    noncurrent_version_expiration {
      noncurrent_days = 90
    }
  }
}

# ---------------------------------------------------------
# ACCESS LOGGING DESTINATION BUCKET
# ---------------------------------------------------------

resource "aws_s3_bucket" "access_logs" {
  # No event-driven consumer is included in this demonstration.
  # checkov:skip=CKV2_AWS_62:No event-driven consumer is in scope for the access-log bucket
  # Cross-region disaster recovery is outside the single-region demo scope.
  # checkov:skip=CKV_AWS_144:Cross-region replication is deferred to avoid additional regional infrastructure and storage costs
  bucket_prefix = "cicd-security-access-logs-"

  tags = {
    Project     = "CI-CD-Security-Pipeline"
    Environment = "Security-Demo"
    Purpose     = "S3 server access logs"
  }

  # Checkov: S3 server access log destination buckets cannot
  # use SSE-KMS encryption. SSE-S3 is used as required.
  # checkov:skip=CKV_AWS_145:S3 server access log destination requires SSE-S3 encryption
  # Checkov: S3 server access log destination cannot log to itself.
  # checkov:skip=CKV_AWS_18:Self-logging destination bucket is not supported
}

resource "aws_s3_bucket_versioning" "access_logs" {
  bucket = aws_s3_bucket.access_logs.id

  versioning_configuration {
    status = "Enabled"
  }
}
resource "aws_s3_bucket_server_side_encryption_configuration" "access_logs" {
  bucket = aws_s3_bucket.access_logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "access_logs" {
  bucket = aws_s3_bucket.access_logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "access_logs" {
  bucket = aws_s3_bucket.access_logs.id

  rule {
    id     = "access-log-retention"
    status = "Enabled"

    filter {}

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }

    expiration {
      days = 365
    }
  }
}

# ---------------------------------------------------------
# ACCESS LOG DELIVERY PERMISSION
# ---------------------------------------------------------

data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "access_logs" {
  statement {
    sid    = "AllowS3ServerAccessLogDelivery"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["logging.s3.amazonaws.com"]
    }

    actions = [
      "s3:PutObject"
    ]

    resources = [
      "${aws_s3_bucket.access_logs.arn}/artifact-bucket-logs/*"
    ]

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = [aws_s3_bucket.secure_artifacts.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

resource "aws_s3_bucket_policy" "access_logs" {
  bucket = aws_s3_bucket.access_logs.id
  policy = data.aws_iam_policy_document.access_logs.json
}

# ---------------------------------------------------------
# ARTIFACT BUCKET ACCESS LOGGING
# ---------------------------------------------------------

resource "aws_s3_bucket_logging" "secure_artifacts" {
  bucket = aws_s3_bucket.secure_artifacts.id

  target_bucket = aws_s3_bucket.access_logs.id
  target_prefix = "artifact-bucket-logs/"

  depends_on = [
    aws_s3_bucket_policy.access_logs
  ]
}

# ---------------------------------------------------------
# ENFORCE TLS FOR ARTIFACT BUCKET
# ---------------------------------------------------------

data "aws_iam_policy_document" "require_tls" {
  statement {
    sid    = "DenyInsecureTransport"
    effect = "Deny"

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = ["s3:*"]

    resources = [
      aws_s3_bucket.secure_artifacts.arn,
      "${aws_s3_bucket.secure_artifacts.arn}/*"
    ]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "require_tls" {
  bucket = aws_s3_bucket.secure_artifacts.id
  policy = data.aws_iam_policy_document.require_tls.json
}
