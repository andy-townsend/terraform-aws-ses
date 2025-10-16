# Module Usage


## Initial deployment

When the module is initially deployed (to the connected-nonprod-dev-uk account), use the following config.

```
module "ses" {
  source = "git::ssh://git@github.com:andy-townsend/terraform-aws-ses.git?ref=main"

  providers = {
    aws                        = aws
    aws.networking             = aws.networking
  }

  account_naming_construct = "${local.organisation_unit}-${local.environment}-${local.location}"
  platform_name            = local.platform_name

  zone_id                        = local.root_hosted_zone_id
  enable_verification             = true
  enable_spf_record              = true
  enable_spf_mail_from_record    = false
  enable_incoming_email_record   = false
  enable_from_domain_record      = false
  enable_dmarc_txt_record        = false
  sns_topic_subscription_enabled = false
  sns_topic_protocol             = "https"
  sns_topic_endpoint             = "https://emailsuppression.${local.sub_domain}.mydomain.com/v1/add-email"
  iam_name                       = "${local.organisation_unit}-${local.environment}-${local.location}-smtp-user"

  sns_critical_topic    = [module.sns-pagerduty.sns_critical_alerts_arn]
  sns_noncritical_topic = [module.sns-pagerduty.sns_noncritical_alerts_arn]

  tags = {}
```

When you deploy this module in other accounts after it has already been deployed, you need to use the following config as there are certain records that need to be disabled as we can't have multiple TXT records with the same values.

```
module "ses" {
  source = "git::ssh://git@github.com:andy-townsend/terraform-aws-ses.git?ref=main"

  providers = {
    aws                        = aws
    aws.networking             = aws.networking
  }

  account_naming_construct = "${local.organisation_unit}-${local.environment}-${local.location}"
  platform_name            = local.platform_name

  zone_id                        = local.root_hosted_zone_id
  enable_verification             = true
  enable_spf_record              = true
  enable_spf_mail_from_record    = false
  enable_incoming_email_record   = false
  enable_from_domain_record      = false
  enable_dmarc_txt_record        = false
  sns_topic_subscription_enabled = false
  sns_topic_protocol             = "https"
  sns_topic_endpoint             = "https://emailsuppression.${local.sub_domain}.mydomain.com/v1/add-email"
  iam_name                       = "${local.organisation_unit}-${local.environment}-${local.location}-smtp-user"

  sns_critical_topic    = [module.sns-pagerduty.sns_critical_alerts_arn]
  sns_noncritical_topic = [module.sns-pagerduty.sns_noncritical_alerts_arn]

  tags = {}
}
```

If the suppression service has yet to be deployed in the cluster, you'll need to set `sns_topic_subscription_enabled` to false and come back and change it to true once that is deployed.