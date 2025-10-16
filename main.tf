#####
# CW Alarms
#####
module "cloudwatch" {
  source                    = "./cloudwatch-alarms"
  account_naming_construct  = var.account_naming_construct
  monitoring_enabled        = var.monitoring_enabled
  platform_name             = var.platform_name
  tags                      = var.tags
  cw_config_threshold       = var.cw_config_threshold
  cw_config_actions_enabled = var.cw_config_actions_enabled
  cw_config_enabled         = var.cw_config_enabled
  sns_critical_topic        = var.sns_critical_topic
  sns_noncritical_topic     = var.sns_noncritical_topic
  domain_name               = data.aws_route53_zone.domain.name
}

module "legacy_cloudwatch" {
  count                     = var.create_legacy_dciq_ses_domains ? 1 : 0
  source                    = "./cloudwatch-alarms"
  account_naming_construct  = var.account_naming_construct
  monitoring_enabled        = var.monitoring_enabled
  platform_name             = var.platform_name
  tags                      = var.tags
  cw_config_threshold       = var.cw_config_threshold
  cw_config_actions_enabled = var.cw_config_actions_enabled
  cw_config_enabled         = var.cw_config_enabled
  sns_critical_topic        = var.sns_critical_topic
  sns_noncritical_topic     = var.sns_noncritical_topic
  domain_name               = data.aws_route53_zone.legacy_domain[0].name
}
