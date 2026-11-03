# ------------------------------------------------------------------------------
# App → Firehose Role (assumed by devices through the Cognito identity pool)
# ------------------------------------------------------------------------------

# Treat this role as public: anyone with the app can extract its credentials,
# so it gets exactly one action on exactly one stream.
resource "aws_iam_role" "app_firehose" {
  name = "${local.name_prefix}-app-firehose"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = "cognito-identity.amazonaws.com"
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "cognito-identity.amazonaws.com:aud" = aws_cognito_identity_pool.telemetry.id
          }
          "ForAnyValue:StringLike" = {
            "cognito-identity.amazonaws.com:amr" = var.allow_unauthenticated_identities ? ["authenticated", "unauthenticated"] : ["authenticated"]
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "app_firehose" {
  name = "${local.name_prefix}-app-firehose"
  role = aws_iam_role.app_firehose.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "firehose:PutRecordBatch"
        Resource = aws_kinesis_firehose_delivery_stream.telemetry.arn
      }
    ]
  })
}

# ------------------------------------------------------------------------------
# Firehose → S3 Role
# ------------------------------------------------------------------------------

resource "aws_iam_role" "firehose_s3" {
  name = "${local.name_prefix}-firehose-s3"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "firehose.amazonaws.com"
        }
        Action = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = local.account_id
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "firehose_s3" {
  name = "${local.name_prefix}-firehose-s3"
  role = aws_iam_role.firehose_s3.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:AbortMultipartUpload",
          "s3:GetBucketLocation",
          "s3:GetObject",
          "s3:ListBucket",
          "s3:ListBucketMultipartUploads",
          "s3:PutObject"
        ]
        Resource = [
          aws_s3_bucket.telemetry.arn,
          "${aws_s3_bucket.telemetry.arn}/*"
        ]
      }
    ]
  })
}

# ------------------------------------------------------------------------------
# Glue Crawler Role
# ------------------------------------------------------------------------------

resource "aws_iam_role" "glue_crawler" {
  name = "${local.name_prefix}-glue-crawler"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "glue.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "glue_service" {
  role       = aws_iam_role.glue_crawler.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}

resource "aws_iam_role_policy" "glue_s3" {
  name = "${local.name_prefix}-glue-s3"
  role = aws_iam_role.glue_crawler.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.telemetry.arn,
          "${aws_s3_bucket.telemetry.arn}/*"
        ]
      }
    ]
  })
}
