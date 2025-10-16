variable "zone_id" {
  type        = string
  description = "Route53 Zone ID belonging to the desired domain"
}

variable "enable_verification" {
  description = "Control whether or not to verify SES DNS records."
  type        = bool
  default     = true
}

variable "enable_incoming_email_record" {
  description = "Control whether or not to handle incoming emails"
  type        = string
  default     = true
}

variable "enable_spf_record" {
  description = "Control whether or not to set SPF records."
  type        = bool
  default     = true
}

variable "enable_spf_mail_from_record" {
  description = "Control whether or not to set SPF mail from records."
  type        = bool
  default     = true
}


variable "spf_txt_record" {
  description = "DNS TXT record for SPF to tell email providers which servers are allowed to send email from their domains. Variable is portion of the SPF TXT record."
  type        = string
  default     = "v=spf1 include:amazonses.com -all"
}

variable "additional_verification_tokens" {
  type        = list(string)
  description = "List of additional verification SES domain tokens that will added to verfication Route53 record."
  default     = []
}

variable "enable_dkim_record" {
  description = "Control whether or not to create route53 DNS record for SES DKIM."
  type        = bool
  default     = true
}

variable "enable_dmarc_txt_record" {
  description = "Control whether or not to create route53 DNS record for DMARC"
  type        = bool
  default     = true
}

variable "enable_from_domain_record" {
  type        = bool
  description = "Control whether or not to create route53 DNS record for SES mail from domain."
  default     = true
}

variable "additional_mail_from_records" {
  type        = list(string)
  description = "List of additional records to be added to mail_from_domain Route53 record, e.g. \"10 feedback-smtp.us-east-1.amazonses.com\""
  default     = []
}

variable "additional_incoming_email_records" {
  type        = list(string)
  description = "List of additional records to be added to mx_receive Route53 record, e.g. \"10 inbound-smtp.us-east-1.amazonses.com\""
  default     = []
}

variable "account_naming_construct" {
  description = "The base building block for naming resources. Should match what's defined in the naming convention"
  type        = string
  default     = ""
}

variable "platform_name" {
  description = "The platform name that this instance belongs to."
  type        = string
}


variable "monitoring_enabled" {
  description = "Whether cloudwatch alarms are enabled for this module."
  type        = bool
  default     = true
}

variable "evaluation_period" {
  type        = string
  default     = "5"
  description = "The evaluation period over which to use when triggering alarms."
}

variable "statistic_period" {
  type        = string
  default     = "60"
  description = "The number of seconds that make each statistic period."
}

variable "actions_alarm" {
  type        = list(string)
  default     = []
  description = "A list of actions to take when alarms are triggered. Will likely be an SNS topic for event distribution."
}

variable "actions_ok" {
  type        = list(string)
  default     = []
  description = "A list of actions to take when alarms are cleared. Will likely be an SNS topic for event distribution."
}


variable "cw_config_threshold" {
  type = object({
    ses_reputation_bounce_rate    = number
    ses_reputation_complaint_rate = number
  })

  default = ({
    ses_reputation_bounce_rate    = 0.05
    ses_reputation_complaint_rate = 0.001
  })
}

variable "cw_config_actions_enabled" {
  type = object({
    ses_reputation_bounce_rate    = bool
    ses_reputation_complaint_rate = bool
  })

  default = ({
    ses_reputation_bounce_rate    = false
    ses_reputation_complaint_rate = false
  })
}

variable "cw_config_enabled" {
  type = object({
    ses_reputation_bounce_rate    = bool
    ses_reputation_complaint_rate = bool
  })

  default = ({
    ses_reputation_bounce_rate    = true
    ses_reputation_complaint_rate = true
  })
}

variable "sns_critical_topic" {
  description = "SNS topic for critical actions to take when alarms are triggered."
  type        = list(string)
  default     = []
}

variable "sns_noncritical_topic" {
  description = "SNS topic for critical actions to take when alarms are triggered."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = ""
  type        = map(any)
}

variable "iam_name" {
  type        = string
  default     = ""
  description = "IAM username."
}

variable "sns_topic_protocol" {
  type        = string
  default     = "http"
  description = "Protocol used by SNS topic subscriptions"
}

variable "sns_topic_endpoint" {
  type        = string
  default     = "http://suppression.datixcloudiq.co.uk/v1/add-email"
  description = "Endpoint where we send bounce/complaints notifications via SNS"
}

variable "ses_logs_expiration" {
  type        = string
  description = "How many days to keep the SES Logs in S3"
  default     = "30"
}

variable "sns_topic_subscription_enabled" {
  type        = bool
  description = "Whether to create the SNS topics to send bounces/complants via HTTP."
  default     = false
}

variable "sns_confirmation_timeout" {
  type = number
  description = "Number of minutes to wait in retrying mode for fetching subscription arn"
  default = 5
}

variable "create_legacy_dciq_ses_domains" {
  type        = bool
  description = "Create email domain for the legacy DCIQ domains"
  default     = false
}

variable "legacy_zone_id" {
  type        = string
  description = "Route53 Zone ID for the legacy domains"
  default     = ""
}
