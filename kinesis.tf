resource "aws_kinesis_firehose_delivery_stream" "extended_s3_stream" {
  name        = "kinesis-firehose-extended-s3-ses-stream"
  destination = "extended_s3"

  extended_s3_configuration {
    role_arn   = aws_iam_role.s3_role.arn
    bucket_arn = module.firehose_bucket.s3_bucket_arn
    prefix     = "${aws_ses_domain_identity.main.domain}/"
  }
}

resource "aws_kinesis_firehose_delivery_stream" "legacy_extended_s3_stream" {
  count       = var.create_legacy_dciq_ses_domains ? 1 : 0
  name        = "kinesis-firehose-extended-s3-legacy-ses-stream"
  destination = "extended_s3"

  extended_s3_configuration {
    role_arn   = aws_iam_role.s3_role.arn
    bucket_arn = module.firehose_bucket.s3_bucket_arn
    prefix     = "${aws_ses_domain_identity.legacy_main[0].domain}/"
  }
}


#tfsec:ignore:aws-s3-enable-bucket-logging
module "firehose_bucket" {
  source = "git::ssh://git@bitbucket.org/datixltd/terraform-aws-s3-bucket.git"

  bucket = "${data.aws_caller_identity.current.account_id}-ses-logs"
  #acl    = "private"

  versioning = {
    enabled = true
  }

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
    }
  }

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  control_object_ownership = true
  object_ownership         = "BucketOwnerEnforced"

  attach_elb_log_delivery_policy        = false
  attach_lb_log_delivery_policy         = false
  attach_deny_insecure_transport_policy = true
  attach_require_latest_tls_policy      = false

  lifecycle_rule = [
    {
      id      = "expire_ses_logs"
      enabled = true
      prefix  = ""

      tags = {
        rule             = "expire_ses_logs"
        autoclean        = "true"
        retention_period = var.ses_logs_expiration
      }

      expiration = {
        days = var.ses_logs_expiration
      }
    }
  ]

}


data "aws_iam_policy_document" "assume_role_policy" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type = "Service"
      identifiers = [
        "firehose.amazonaws.com",
        "ses.amazonaws.com"
      ]
    }
  }
}

resource "aws_iam_role" "kinesis_role" {
  name               = "ses_kinesis_role"
  assume_role_policy = data.aws_iam_policy_document.assume_role_policy.json
}

data "aws_iam_policy_document" "kinesis_role" {

  statement {
    sid = "AllowReadStream"
    actions = [
      "kinesis:DescribeStream",
      "kinesis:GetRecords",
      "kinesis:GetShardIterator",
      "kinesis:ListShards",
      "firehose:PutRecord",
      "firehose:PutRecordBatch"
    ]
    effect = "Allow"
    resources = [
      aws_kinesis_firehose_delivery_stream.extended_s3_stream.arn,
      aws_kinesis_firehose_delivery_stream.legacy_extended_s3_stream[0].arn
    ]
  }

}

resource "aws_iam_policy" "kinesis_role" {
  name   = aws_iam_role.kinesis_role.name
  path   = "/"
  policy = data.aws_iam_policy_document.kinesis_role.json
}

resource "aws_iam_role_policy_attachment" "kinesis_role" {
  role       = aws_iam_role.kinesis_role.name
  policy_arn = aws_iam_policy.kinesis_role.arn
}

resource "aws_iam_role" "s3_role" {
  name               = "ses_s3_role"
  assume_role_policy = data.aws_iam_policy_document.assume_role_policy.json
}

#tfsec:ignore:aws-iam-no-policy-wildcards
data "aws_iam_policy_document" "s3_role" {

  statement {
    sid = "AllowBucketSync"
    actions = [
      "s3:AbortMultipartUpload",
      "s3:GetBucketLocation",
      "s3:GetObject",
      "s3:ListBucket",
      "s3:ListBucketMultipartUploads",
      "s3:PutObject"
    ]
    effect = "Allow"
    resources = [
      module.firehose_bucket.s3_bucket_arn,
      "${module.firehose_bucket.s3_bucket_arn}/*"
    ]
  }
}

resource "aws_iam_policy" "s3_role" {
  name   = aws_iam_role.s3_role.name
  path   = "/"
  policy = data.aws_iam_policy_document.s3_role.json
}

resource "aws_iam_role_policy_attachment" "s3_role" {
  role       = aws_iam_role.s3_role.name
  policy_arn = aws_iam_policy.s3_role.arn
}