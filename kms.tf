resource "aws_kms_key" "email_feedback_topic_kms" {
  description             = "KMS key to encrypt email_feedback_topic"
  deletion_window_in_days = 10
  enable_key_rotation     = true
  policy                  = data.aws_iam_policy_document.email_feedback_topic_kms_policy.json
}

resource "aws_kms_alias" "email_feedback_topic_kms" {
  name          = "alias/email_feedback_topic_kms"
  target_key_id = aws_kms_key.email_feedback_topic_kms.key_id
}

resource "aws_kms_key" "ses_secrets_manager_kms" {
  description             = "KMS key to encrypt secrets manager secrets for SES"
  deletion_window_in_days = 10
  enable_key_rotation     = true
}

resource "aws_kms_alias" "ses_secrets_manager_kms_alias" {
  name          = "alias/ses_secrets_manager_kms"
  target_key_id = aws_kms_key.ses_secrets_manager_kms.key_id
}