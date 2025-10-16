resource "aws_sns_topic" "email_feedback_topic" {
  name              = "${var.account_naming_construct}_email_feedback_topic"
  kms_master_key_id = aws_kms_alias.email_feedback_topic_kms.name
}

resource "aws_sns_topic_policy" "email_feedback_topic_policy" {
  arn    = aws_sns_topic.email_feedback_topic.arn
  policy = data.aws_iam_policy_document.email_feedback_sns_topic_policy.json
}

# This subscription can't be created until the suppression service is running within the cluster
resource "aws_sns_topic_subscription" "email_feedback_topic_http_endpoint" {
  count                           = var.sns_topic_subscription_enabled ? 1 : 0
  topic_arn                       = aws_sns_topic.email_feedback_topic.arn
  protocol                        = var.sns_topic_protocol
  endpoint                        = var.sns_topic_endpoint
  endpoint_auto_confirms          = true
  confirmation_timeout_in_minutes = var.sns_confirmation_timeout
}
