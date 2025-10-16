data "aws_region" "current" {}

data "aws_caller_identity" "current" {}

data "aws_route53_zone" "domain" {
  provider = aws.networking
  zone_id  = var.zone_id
}

data "aws_route53_zone" "legacy_domain" {
  count    = var.create_legacy_dciq_ses_domains ? 1 : 0
  provider = aws.legacy-dns
  zone_id  = var.legacy_zone_id
}


data "dns_txt_record_set" "amazonses_spf_record" {
  host = data.aws_route53_zone.domain.name
}

data "dns_txt_record_set" "legacy_amazonses_spf_record" {
  count = var.create_legacy_dciq_ses_domains ? 1 : 0
  host  = data.aws_route53_zone.legacy_domain[0].name
}

# SNS access policy document data source
data "aws_iam_policy_document" "email_feedback_sns_topic_policy" {
  policy_id = "__default_policy_ID"

  statement {
    actions = [
      "SNS:GetTopicAttributes",
      "SNS:SetTopicAttributes",
      "SNS:AddPermission",
      "SNS:RemovePermission",
      "SNS:DeleteTopic",
      "SNS:Subscribe",
      "SNS:ListSubscriptionsByTopic",
      "SNS:Publish"
    ]

    effect = "Allow"
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }

    resources = [aws_sns_topic.email_feedback_topic.arn]
    sid       = "__default_policy_ID"
  }

  statement {
    actions = [
      "SNS:Publish"
    ]

    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["ses.amazonaws.com"]
    }

    resources = [aws_sns_topic.email_feedback_topic.arn]
    sid       = "allow SES to publish to SNS"
  }
}

data "aws_iam_policy_document" "email_feedback_topic_kms_policy" {
  policy_id = "key-default-1"

  statement {
    actions = [
      "kms:*"
    ]

    effect = "Allow"
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }

    resources = ["*"]
    sid       = "Enable IAM User Permissions"
  }

  statement {
    actions = [
      "kms:Decrypt",
      "kms:GenerateDataKey"
    ]

    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["ses.amazonaws.com"]
    }

    resources = ["*"]
    sid       = "allow SES to publish to SNS"
  }
}
