# terraform-aws-ses

Terraform module to configure a domain hosted on Route53 to work with AWS Simple Email Service (SES). Module supports both single and multi regional deployments.

These types of resources are created:

* TXT record for SPF validation
* Custom TXT record for SPF validation
* Custom MAIL FROM domain
* CNAME records for DKIM verification
* SES Verfication for the domain
* MX record pointing to AWS's SMTP endpoint
* DMARC TXT record
* KMS key for encrypting SNS Topic
* SMTP IAM User/Credentials stored in AWS Secrets Manager
* SMTP Logging via Kinesis Firehose/S3
* Athena queries for creating table/view for querying SMTP Logs in S3


## Manual Tasks

### Production Mode
The following code will need to be ran on each account in order to get SES out of sandbox mode and into production mode. Whilst SES is in the Sandbox mode, it will only be able to send emails to the `mydomain.cloud` domain. Once in production mode, it should be able to send to any address.

```
# Code to request account removed from sandbox
aws sesv2 put-account-details \
--production-access-enabled \
--mail-type TRANSACTIONAL \
--website-url https://example.com \
--use-case-description "Use case description" \
--additional-contact-email-addresses info@example.com \
--contact-language EN
```

### Athena Queries for Logging

Once deployed, login to the account and go to Athena. You'll need to run the `create_sesmaster_table` and then the `create_vwsesmaster_view` queries.

### Dedicated IPs

Currently its not possible to setup dedicated sending IPs within Terraform for SES. For production accounts, we will need to follow this process for requested IPs via the SES console.

https://docs.aws.amazon.com/ses/latest/dg/dedicated-ip-case.html#dedicated-ip-case-request

Once that is fulfilled by AWS, we'll need to create the dedicated IP Pool and associate it with the my-configuration-set, instructions for that can be found here - https://docs.aws.amazon.com/ses/latest/dg/dedicated-ip-pools.html

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.1.7 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 4.37.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 4.37.0 |
| <a name="provider_aws.networking"></a> [aws.networking](#provider\_aws.networking) | >= 4.37.0 |
| <a name="provider_dns"></a> [dns](#provider\_dns) | n/a |
| <a name="provider_null"></a> [null](#provider\_null) | n/a |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_cloudwatch"></a> [cloudwatch](#module\_cloudwatch) | ./cloudwatch-alarms | n/a |
| <a name="module_firehose_bucket"></a> [firehose\_bucket](#module\_firehose\_bucket) | git::ssh://git@bitbucket.org/datixltd/terraform-aws-s3-bucket.git | n/a |

## Resources

| Name | Type |
|------|------|
| [aws_athena_named_query.create_sesmaster_table](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/athena_named_query) | resource |
| [aws_athena_named_query.create_vwsesmaster_view_query](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/athena_named_query) | resource |
| [aws_iam_access_key.default](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_access_key) | resource |
| [aws_iam_policy.kinesis_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.s3_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_role.kinesis_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.s3_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy_attachment.kinesis_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.s3_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_user.default](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_user) | resource |
| [aws_iam_user_policy.default](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_user_policy) | resource |
| [aws_kinesis_firehose_delivery_stream.extended_s3_stream](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kinesis_firehose_delivery_stream) | resource |
| [aws_kms_alias.email_feedback_topic_kms](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_alias) | resource |
| [aws_kms_alias.ses_secrets_manager_kms_alias](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_alias) | resource |
| [aws_kms_key.email_feedback_topic_kms](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |
| [aws_kms_key.ses_secrets_manager_kms](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/kms_key) | resource |
| [aws_route53_record.mx_receive](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.route_53_dmarc_txt](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.ses_dkim_record](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.ses_domain_mail_from_mx](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.spf_domain](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.spf_mail_from](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_secretsmanager_secret.smtp_password](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret) | resource |
| [aws_secretsmanager_secret.smtp_username](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret) | resource |
| [aws_secretsmanager_secret_version.smtp_password_secret](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |
| [aws_secretsmanager_secret_version.smtp_username_secret](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |
| [aws_ses_configuration_set.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ses_configuration_set) | resource |
| [aws_ses_domain_dkim.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ses_domain_dkim) | resource |
| [aws_ses_domain_identity.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ses_domain_identity) | resource |
| [aws_ses_domain_identity_verification.verification](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ses_domain_identity_verification) | resource |
| [aws_ses_domain_mail_from.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ses_domain_mail_from) | resource |
| [aws_ses_event_destination.cloudwatch](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ses_event_destination) | resource |
| [aws_ses_event_destination.kinesis](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ses_event_destination) | resource |
| [aws_ses_event_destination.sns](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ses_event_destination) | resource |
| [aws_ses_identity_notification_topic.bounce_notifications_sns](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ses_identity_notification_topic) | resource |
| [aws_ses_identity_notification_topic.complaint_notifications_sns](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ses_identity_notification_topic) | resource |
| [aws_sns_topic.email_feedback_topic](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sns_topic) | resource |
| [aws_sns_topic_policy.email_feedback_topic_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sns_topic_policy) | resource |
| [aws_sns_topic_subscription.email_feedback_topic_http_endpoint](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sns_topic_subscription) | resource |
| [null_resource.associate_configuration_set](https://registry.terraform.io/providers/hashicorp/null/latest/docs/resources/resource) | resource |
| [null_resource.disable-ses-account-lvl-suppression](https://registry.terraform.io/providers/hashicorp/null/latest/docs/resources/resource) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.allow_iam_name_to_send_emails](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.assume_role_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.email_feedback_sns_topic_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.email_feedback_topic_kms_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.kinesis_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.s3_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_region.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/region) | data source |
| [aws_route53_zone.domain](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/route53_zone) | data source |
| [dns_txt_record_set.amazonses_spf_record](https://registry.terraform.io/providers/hashicorp/dns/latest/docs/data-sources/txt_record_set) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_account_naming_construct"></a> [account\_naming\_construct](#input\_account\_naming\_construct) | The base building block for naming resources. Should match what's defined in the naming convention | `string` | `""` | no |
| <a name="input_actions_alarm"></a> [actions\_alarm](#input\_actions\_alarm) | A list of actions to take when alarms are triggered. Will likely be an SNS topic for event distribution. | `list(string)` | `[]` | no |
| <a name="input_actions_ok"></a> [actions\_ok](#input\_actions\_ok) | A list of actions to take when alarms are cleared. Will likely be an SNS topic for event distribution. | `list(string)` | `[]` | no |
| <a name="input_additional_incoming_email_records"></a> [additional\_incoming\_email\_records](#input\_additional\_incoming\_email\_records) | List of additional records to be added to mx\_receive Route53 record, e.g. "10 inbound-smtp.us-east-1.amazonses.com" | `list(string)` | `[]` | no |
| <a name="input_additional_mail_from_records"></a> [additional\_mail\_from\_records](#input\_additional\_mail\_from\_records) | List of additional records to be added to mail\_from\_domain Route53 record, e.g. "10 feedback-smtp.us-east-1.amazonses.com" | `list(string)` | `[]` | no |
| <a name="input_additional_verification_tokens"></a> [additional\_verification\_tokens](#input\_additional\_verification\_tokens) | List of additional verification SES domain tokens that will added to verfication Route53 record. | `list(string)` | `[]` | no |
| <a name="input_cw_config_actions_enabled"></a> [cw\_config\_actions\_enabled](#input\_cw\_config\_actions\_enabled) | n/a | <pre>object({<br>    ses_reputation_bounce_rate    = bool<br>    ses_reputation_complaint_rate = bool<br>  })</pre> | <pre>{<br>  "ses_reputation_bounce_rate": false,<br>  "ses_reputation_complaint_rate": false<br>}</pre> | no |
| <a name="input_cw_config_enabled"></a> [cw\_config\_enabled](#input\_cw\_config\_enabled) | n/a | <pre>object({<br>    ses_reputation_bounce_rate    = bool<br>    ses_reputation_complaint_rate = bool<br>  })</pre> | <pre>{<br>  "ses_reputation_bounce_rate": true,<br>  "ses_reputation_complaint_rate": true<br>}</pre> | no |
| <a name="input_cw_config_threshold"></a> [cw\_config\_threshold](#input\_cw\_config\_threshold) | n/a | <pre>object({<br>    ses_reputation_bounce_rate    = number<br>    ses_reputation_complaint_rate = number<br>  })</pre> | <pre>{<br>  "ses_reputation_bounce_rate": 0.05,<br>  "ses_reputation_complaint_rate": 0.001<br>}</pre> | no |
| <a name="input_enable_dkim_record"></a> [enable\_dkim\_record](#input\_enable\_dkim\_record) | Control whether or not to create route53 DNS record for SES DKIM. | `bool` | `true` | no |
| <a name="input_enable_dmarc_txt_record"></a> [enable\_dmarc\_txt\_record](#input\_enable\_dmarc\_txt\_record) | Control whether or not to create route53 DNS record for DMARC | `bool` | `true` | no |
| <a name="input_enable_from_domain_record"></a> [enable\_from\_domain\_record](#input\_enable\_from\_domain\_record) | Control whether or not to create route53 DNS record for SES mail from domain. | `bool` | `true` | no |
| <a name="input_enable_incoming_email_record"></a> [enable\_incoming\_email\_record](#input\_enable\_incoming\_email\_record) | Control whether or not to handle incoming emails | `string` | `true` | no |
| <a name="input_enable_spf_mail_from_record"></a> [enable\_spf\_mail\_from\_record](#input\_enable\_spf\_mail\_from\_record) | Control whether or not to set SPF mail from records. | `bool` | `true` | no |
| <a name="input_enable_spf_record"></a> [enable\_spf\_record](#input\_enable\_spf\_record) | Control whether or not to set SPF records. | `bool` | `true` | no |
| <a name="input_enable_verification"></a> [enable\_verification](#input\_enable\_verification) | Control whether or not to verify SES DNS records. | `bool` | `true` | no |
| <a name="input_evaluation_period"></a> [evaluation\_period](#input\_evaluation\_period) | The evaluation period over which to use when triggering alarms. | `string` | `"5"` | no |
| <a name="input_iam_name"></a> [iam\_name](#input\_iam\_name) | IAM username. | `string` | `""` | no |
| <a name="input_monitoring_enabled"></a> [monitoring\_enabled](#input\_monitoring\_enabled) | Whether cloudwatch alarms are enabled for this module. | `bool` | `true` | no |
| <a name="input_platform_name"></a> [platform\_name](#input\_platform\_name) | The platform name that this instance belongs to. | `string` | n/a | yes |
| <a name="input_ses_logs_expiration"></a> [ses\_logs\_expiration](#input\_ses\_logs\_expiration) | How many days to keep the SES Logs in S3 | `string` | `"30"` | no |
| <a name="input_sns_confirmation_timeout"></a> [sns\_confirmation\_timeout](#input\_sns\_confirmation\_timeout) | Number of minutes to wait in retrying mode for fetching subscription arn | `number` | `5` | no |
| <a name="input_sns_critical_topic"></a> [sns\_critical\_topic](#input\_sns\_critical\_topic) | SNS topic for critical actions to take when alarms are triggered. | `list(string)` | `[]` | no |
| <a name="input_sns_noncritical_topic"></a> [sns\_noncritical\_topic](#input\_sns\_noncritical\_topic) | SNS topic for critical actions to take when alarms are triggered. | `list(string)` | `[]` | no |
| <a name="input_sns_topic_endpoint"></a> [sns\_topic\_endpoint](#input\_sns\_topic\_endpoint) | Endpoint where we send bounce/complaints notifications via SNS | `string` | `"http://suppression.datixcloudiq.co.uk/v1/add-email"` | no |
| <a name="input_sns_topic_protocol"></a> [sns\_topic\_protocol](#input\_sns\_topic\_protocol) | Protocol used by SNS topic subscriptions | `string` | `"http"` | no |
| <a name="input_sns_topic_subscription_enabled"></a> [sns\_topic\_subscription\_enabled](#input\_sns\_topic\_subscription\_enabled) | Whether to create the SNS topics to send bounces/complants via HTTP. | `bool` | `false` | no |
| <a name="input_spf_txt_record"></a> [spf\_txt\_record](#input\_spf\_txt\_record) | DNS TXT record for SPF to tell email providers which servers are allowed to send email from their domains. Variable is portion of the SPF TXT record. | `string` | `"v=spf1 include:amazonses.com -all"` | no |
| <a name="input_statistic_period"></a> [statistic\_period](#input\_statistic\_period) | The number of seconds that make each statistic period. | `string` | `"60"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | n/a | `map(any)` | n/a | yes |
| <a name="input_zone_id"></a> [zone\_id](#input\_zone\_id) | Route53 Zone ID belonging to the desired domain | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_ses_domain_identity_verification_token"></a> [ses\_domain\_identity\_verification\_token](#output\_ses\_domain\_identity\_verification\_token) | SES domain verification token. |
| <a name="output_ses_identity_arn"></a> [ses\_identity\_arn](#output\_ses\_identity\_arn) | SES identity ARN. |
<!-- END_TF_DOCS -->