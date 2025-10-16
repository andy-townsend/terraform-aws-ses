resource "aws_cloudwatch_metric_alarm" "ses_reputation_bounce_rate" {
  count               = var.monitoring_enabled && var.cw_config_enabled.ses_reputation_bounce_rate ? 1 : 0
  alarm_name          = "${var.account_naming_construct}_${var.platform_name}_${var.domain_name}_ses_reputation_bounce_rate"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = var.evaluation_period
  metric_name         = "Reputation.BounceRate"
  namespace           = "AWS/SES"
  threshold           = var.cw_config_threshold.ses_reputation_bounce_rate
  period              = var.statistic_period
  statistic           = "Average"
  alarm_description   = "This metric monitors ses reputation bounce rate for the ${var.domain_name} domain"
  alarm_actions       = var.sns_critical_topic
  ok_actions          = var.sns_critical_topic
  treat_missing_data  = "ignore"

  tags = merge(
    {
      "Name" = "${var.account_naming_construct}_${var.platform_name}_${var.domain_name}_ses_reputation_bounce_rate"
    },
    var.tags,
  )
}

resource "aws_cloudwatch_metric_alarm" "ses_reputation_complaint_rate" {
  count               = var.monitoring_enabled && var.cw_config_enabled.ses_reputation_complaint_rate ? 1 : 0
  alarm_name          = "${var.account_naming_construct}_${var.platform_name}_${var.domain_name}_ses_reputation_complaint_rate"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = var.evaluation_period
  metric_name         = "Reputation.ComplaintRate"
  namespace           = "AWS/SES"
  threshold           = var.cw_config_threshold.ses_reputation_complaint_rate
  period              = var.statistic_period
  statistic           = "Average"
  alarm_description   = "This metric monitors ses reputation complaint rate for the ${var.domain_name} domain"
  alarm_actions       = var.sns_critical_topic
  ok_actions          = var.sns_critical_topic
  treat_missing_data  = "ignore"

  tags = merge(
    {
      "Name" = "${var.account_naming_construct}_${var.platform_name}_${var.domain_name}_ses_reputation_complaint_rate"
    },
    var.tags,
  )
}