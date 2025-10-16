resource "aws_iam_user" "default" {
  count = var.iam_name != "" ? 1 : 0
  name  = var.iam_name
}

resource "aws_iam_group" "ses_access" {
  name = "ses-access"
}

resource "aws_iam_group_policy" "ses_access_policy" {
  name  = "ses_access_policy"
  group = aws_iam_group.ses_access.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "ses:SendRawEmail",
        ]
        Effect   = "Allow"
        Resource = "*"
      },
    ]
  })
}

resource "aws_iam_user_group_membership" "ses_group_membership" {
  user = aws_iam_user.default[0].name

  groups = [
    aws_iam_group.ses_access.name,
  ]
}

resource "aws_iam_access_key" "default" {
  count = var.iam_name != "" ? 1 : 0
  user  = join("", aws_iam_user.default.*.name)
}

resource "aws_secretsmanager_secret" "smtp_username" {
  name       = "${var.iam_name}-username"
  kms_key_id = aws_kms_alias.ses_secrets_manager_kms_alias.arn
}

resource "aws_secretsmanager_secret_version" "smtp_username_secret" {
  secret_id     = aws_secretsmanager_secret.smtp_username.id
  secret_string = aws_iam_access_key.default[0].id
}

resource "aws_secretsmanager_secret" "smtp_password" {
  name       = "${var.iam_name}-password"
  kms_key_id = aws_kms_alias.ses_secrets_manager_kms_alias.arn
}

resource "aws_secretsmanager_secret_version" "smtp_password_secret" {
  secret_id     = aws_secretsmanager_secret.smtp_password.id
  secret_string = aws_iam_access_key.default[0].ses_smtp_password_v4
}
