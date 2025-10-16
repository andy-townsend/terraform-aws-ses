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
  default     = "3600"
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

variable "tags" {
  description = ""
  type        = map(any)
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

variable "domain_name" {
  description = "The domain name that these alerts correspond to"
  type        = string
}