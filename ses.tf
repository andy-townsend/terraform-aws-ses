#####
# Domain Verification
#####
resource "aws_ses_domain_identity" "main" {
  domain = data.aws_route53_zone.domain.name
}

resource "aws_ses_domain_identity" "legacy_main" {
  count  = var.create_legacy_dciq_ses_domains ? 1 : 0
  domain = data.aws_route53_zone.legacy_domain[0].name
}

resource "aws_ses_domain_identity_verification" "verification" {
  count = var.enable_verification ? 1 : 0

  domain     = aws_ses_domain_identity.main.id
  depends_on = [aws_route53_record.ses_dkim_record]
}

resource "aws_ses_domain_identity_verification" "legacy_verification" {
  count = var.enable_verification && var.create_legacy_dciq_ses_domains ? 1 : 0

  domain     = aws_ses_domain_identity.legacy_main[0].id
  depends_on = [aws_route53_record.legacy_ses_dkim_record]
}

#####
# MAIL FROM Domain
#####
resource "aws_ses_domain_mail_from" "main" {
  domain           = aws_ses_domain_identity.main.domain
  mail_from_domain = "bounce.${aws_ses_domain_identity.main.domain}"
}

resource "aws_ses_domain_mail_from" "legacy_main" {
  count            = var.create_legacy_dciq_ses_domains ? 1 : 0
  domain           = aws_ses_domain_identity.legacy_main[0].domain
  mail_from_domain = "bounce.${aws_ses_domain_identity.legacy_main[0].domain}"
}

#####
# DKIM Verification
#####
resource "aws_ses_domain_dkim" "main" {
  domain = aws_ses_domain_identity.main.domain
}

resource "aws_ses_domain_dkim" "legacy_main" {
  count  = var.create_legacy_dciq_ses_domains ? 1 : 0
  domain = aws_ses_domain_identity.legacy_main[0].domain
}

#####
# SES Configuration Set
#####
resource "aws_ses_configuration_set" "this" {
  name                       = "my-configuration-set"
  reputation_metrics_enabled = true
}

resource "aws_ses_event_destination" "cloudwatch" {
  name                   = "event-destination-cloudwatch"
  configuration_set_name = aws_ses_configuration_set.this.name
  enabled                = true
  matching_types         = ["bounce", "complaint"]

  cloudwatch_destination {
    default_value  = "default"
    dimension_name = "dimension"
    value_source   = "emailHeader"
  }
}

resource "aws_ses_event_destination" "sns" {
  name                   = "event-destination-sns"
  configuration_set_name = aws_ses_configuration_set.this.name
  enabled                = true
  matching_types         = ["bounce", "complaint"]

  sns_destination {
    topic_arn = aws_sns_topic.email_feedback_topic.arn
  }
}

resource "aws_ses_event_destination" "kinesis" {
  name                   = "event-destination-kinesis"
  configuration_set_name = aws_ses_configuration_set.this.name
  enabled                = true
  matching_types         = ["send", "reject", "bounce", "complaint", "delivery", "renderingFailure"]

  kinesis_destination {
    stream_arn = aws_kinesis_firehose_delivery_stream.extended_s3_stream.arn
    role_arn   = aws_iam_role.kinesis_role.arn
  }
}

resource "aws_ses_event_destination" "legacy_kinesis" {
  count                  = var.create_legacy_dciq_ses_domains ? 1 : 0
  name                   = "legacy-domain-event-destination-kinesis"
  configuration_set_name = aws_ses_configuration_set.this.name
  enabled                = true
  matching_types         = ["send", "reject", "bounce", "complaint", "delivery", "renderingFailure"]

  kinesis_destination {
    stream_arn = aws_kinesis_firehose_delivery_stream.legacy_extended_s3_stream[0].arn
    role_arn   = aws_iam_role.kinesis_role.arn
  }
}

resource "aws_ses_identity_notification_topic" "bounce_notifications_sns" {
  topic_arn                = aws_sns_topic.email_feedback_topic.arn
  notification_type        = "Bounce"
  identity                 = aws_ses_domain_identity.main.domain
  include_original_headers = true
}

resource "aws_ses_identity_notification_topic" "complaint_notifications_sns" {
  topic_arn                = aws_sns_topic.email_feedback_topic.arn
  notification_type        = "Complaint"
  identity                 = aws_ses_domain_identity.main.domain
  include_original_headers = true
}

resource "aws_ses_identity_notification_topic" "legacy_bounce_notifications_sns" {
  count                    = var.create_legacy_dciq_ses_domains ? 1 : 0
  topic_arn                = aws_sns_topic.email_feedback_topic.arn
  notification_type        = "Bounce"
  identity                 = aws_ses_domain_identity.legacy_main[0].domain
  include_original_headers = true
}

resource "aws_ses_identity_notification_topic" "legacy_complaint_notifications_sns" {
  count                    = var.create_legacy_dciq_ses_domains ? 1 : 0
  topic_arn                = aws_sns_topic.email_feedback_topic.arn
  notification_type        = "Complaint"
  identity                 = aws_ses_domain_identity.legacy_main[0].domain
  include_original_headers = true
}

# Associate configuration set with identity
resource "null_resource" "associate_configuration_set" {
  provisioner "local-exec" {
    command = "aws sesv2 put-email-identity-configuration-set-attributes --email-identity ${data.aws_route53_zone.domain.name} --configuration-set-name ${aws_ses_configuration_set.this.name} --region ${data.aws_region.current.name}"
  }
}

resource "null_resource" "associate_configuration_set_with_legacy_domain" {
  count     = var.create_legacy_dciq_ses_domains ? 1 : 0
  provisioner "local-exec" {
    command = "aws sesv2 put-email-identity-configuration-set-attributes --email-identity ${data.aws_route53_zone.legacy_domain[0].name} --configuration-set-name ${aws_ses_configuration_set.this.name} --region ${data.aws_region.current.name}"
  }
}

# Disable SES Account Level suppression list
resource "null_resource" "disable-ses-account-lvl-suppression" {
  provisioner "local-exec" {
    command = "aws sesv2 put-account-suppression-attributes --suppressed-reasons --region ${data.aws_region.current.name}"
  }
}

