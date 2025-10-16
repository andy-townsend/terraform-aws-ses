resource "aws_athena_named_query" "create_sesmaster_table" {
  name      = "${var.account_naming_construct}_create_sesmaster_table_${aws_ses_domain_identity.main.domain}"
  database  = join("_", [replace("${var.account_naming_construct}", "-", "_"), "db"])
  workgroup = join("_", [replace("${var.account_naming_construct}", "-", "_"), "my_workgroup"])
  query     = <<QUERY
CREATE EXTERNAL TABLE sesmaster (

eventType string,

complaint struct<arrivaldate:string,
complainedrecipients:array<struct<emailaddress:string>>,
complaintfeedbacktype:string,
feedbackid:string,
`timestamp`:string,
useragent:string>,

bounce struct<bouncedrecipients:array<struct<action:string,
diagnosticcode:string,
emailaddress:string,
status:string>>,
bouncesubtype:string,
bouncetype:string,
feedbackid:string,
reportingmta:string,
`timestamp`:string>,

mail struct<`timestamp`:string,
source:string,
sourceArn:string,
sendingAccountId:string,
messageId:string,
destination:string,
headersTruncated:boolean,
headers:array<struct<name:string,
value:string>>,
commonHeaders:struct<`from`:array<string>,
to:array<string>,
messageId:string,
subject:string>,
tags:struct<ses_configurationset:string,
ses_source_ip:string,
ses_outgoing_ip:string,
ses_from_domain:string,
ses_caller_identity:string> >,

send string,

delivery struct<processingtimemillis:int,
recipients:array<string>,
reportingmta:string,
smtpresponse:string,
`timestamp`:string>,

open struct<ipaddress:string,
`timestamp`:string,
userAgent:string>,

reject struct<reason:string>,

click struct<ipAddress:string,
`timestamp`:string,
userAgent:string,
link:string>

)
ROW FORMAT SERDE 'org.openx.data.jsonserde.JsonSerDe'
WITH SERDEPROPERTIES (
"mapping.ses_configurationset"="ses:configuration-set" , "mapping.ses_source_ip"="ses:source-ip" ,
"mapping.ses_from_domain"="ses:from-domain" , "mapping.ses_caller_identity"="ses:caller-identity" ,
"mapping.ses_outgoing_ip"="ses:outgoing-ip" )
LOCATION 's3://${data.aws_caller_identity.current.account_id}-ses-logs/${aws_ses_domain_identity.main.domain}/'
QUERY
}

resource "aws_athena_named_query" "create_legacy_sesmaster_table" {
  count     = var.create_legacy_dciq_ses_domains ? 1 : 0
  name      = "${var.account_naming_construct}_create_sesmaster_table_${aws_ses_domain_identity.legacy_main[0].domain}"
  database  = join("_", [replace("${var.account_naming_construct}", "-", "_"), "db"])
  workgroup = join("_", [replace("${var.account_naming_construct}", "-", "_"), "my_workgroup"])
  query     = <<QUERY
CREATE EXTERNAL TABLE legacy_sesmaster (

eventType string,

complaint struct<arrivaldate:string,
complainedrecipients:array<struct<emailaddress:string>>,
complaintfeedbacktype:string,
feedbackid:string,
`timestamp`:string,
useragent:string>,

bounce struct<bouncedrecipients:array<struct<action:string,
diagnosticcode:string,
emailaddress:string,
status:string>>,
bouncesubtype:string,
bouncetype:string,
feedbackid:string,
reportingmta:string,
`timestamp`:string>,

mail struct<`timestamp`:string,
source:string,
sourceArn:string,
sendingAccountId:string,
messageId:string,
destination:string,
headersTruncated:boolean,
headers:array<struct<name:string,
value:string>>,
commonHeaders:struct<`from`:array<string>,
to:array<string>,
messageId:string,
subject:string>,
tags:struct<ses_configurationset:string,
ses_source_ip:string,
ses_outgoing_ip:string,
ses_from_domain:string,
ses_caller_identity:string> >,

send string,

delivery struct<processingtimemillis:int,
recipients:array<string>,
reportingmta:string,
smtpresponse:string,
`timestamp`:string>,

open struct<ipaddress:string,
`timestamp`:string,
userAgent:string>,

reject struct<reason:string>,

click struct<ipAddress:string,
`timestamp`:string,
userAgent:string,
link:string>

)
ROW FORMAT SERDE 'org.openx.data.jsonserde.JsonSerDe'
WITH SERDEPROPERTIES (
"mapping.ses_configurationset"="ses:configuration-set" , "mapping.ses_source_ip"="ses:source-ip" ,
"mapping.ses_from_domain"="ses:from-domain" , "mapping.ses_caller_identity"="ses:caller-identity" ,
"mapping.ses_outgoing_ip"="ses:outgoing-ip" )
LOCATION 's3://${data.aws_caller_identity.current.account_id}-ses-logs/${aws_ses_domain_identity.legacy_main[0].domain}/'
QUERY
}

resource "aws_athena_named_query" "create_vwsesmaster_view_query" {
  name      = "${var.account_naming_construct}_create_vwsesmaster_view"
  database  = join("_", [replace("${var.account_naming_construct}", "-", "_"), "db"])
  workgroup = join("_", [replace("${var.account_naming_construct}", "-", "_"), "my_workgroup"])
  query     = <<QUERY
CREATE OR REPLACE VIEW vwSESMaster AS
SELECT
eventtype as eventtype
, mail.messageId as mailmessageid
, mail.timestamp as mailtimestamp
, mail.source as mailsource
, mail.sendingAccountId as mailsendingAccountId
, mail.commonHeaders.subject as mailsubject
, mail.tags.ses_configurationset as mailses_configurationset
, mail.tags.ses_source_ip as mailses_source_ip
, mail.tags.ses_from_domain as mailses_from_domain
, mail.tags.ses_outgoing_ip as mailses_outgoing_ip
, delivery.processingtimemillis as deliveryprocessingtimemillis
, delivery.reportingmta as deliveryreportingmta
, delivery.smtpresponse as deliverysmtpresponse
, delivery.timestamp as deliverytimestamp
, delivery.recipients[1] as deliveryrecipient
, open.ipaddress as openipaddress
, open.timestamp as opentimestamp
, open.userAgent as openuseragent
, bounce.bounceType as bouncebounceType
, bounce.bouncesubtype as bouncebouncesubtype
, bounce.feedbackid as bouncefeedbackid
, bounce.timestamp as bouncetimestamp
, bounce.reportingMTA as bouncereportingmta
, click.ipAddress as clickipaddress
, click.timestamp as clicktimestamp
, click.userAgent as clickuseragent
, click.link as clicklink
, complaint.timestamp as complainttimestamp
, complaint.userAgent as complaintuseragent
, complaint.complaintFeedbackType as complaintcomplaintfeedbacktype
, complaint.arrivalDate as complaintarrivaldate
, reject.reason as rejectreason
FROM
sesmaster
QUERY
}

resource "aws_athena_named_query" "create_legacy_vwsesmaster_view_query" {
  name      = "${var.account_naming_construct}_create_legacy_vwsesmaster_view"
  database  = join("_", [replace("${var.account_naming_construct}", "-", "_"), "db"])
  workgroup = join("_", [replace("${var.account_naming_construct}", "-", "_"), "my_workgroup"])
  query     = <<QUERY
CREATE OR REPLACE VIEW legacy_vwSESMaster AS
SELECT
eventtype as eventtype
, mail.messageId as mailmessageid
, mail.timestamp as mailtimestamp
, mail.source as mailsource
, mail.sendingAccountId as mailsendingAccountId
, mail.commonHeaders.subject as mailsubject
, mail.tags.ses_configurationset as mailses_configurationset
, mail.tags.ses_source_ip as mailses_source_ip
, mail.tags.ses_from_domain as mailses_from_domain
, mail.tags.ses_outgoing_ip as mailses_outgoing_ip
, delivery.processingtimemillis as deliveryprocessingtimemillis
, delivery.reportingmta as deliveryreportingmta
, delivery.smtpresponse as deliverysmtpresponse
, delivery.timestamp as deliverytimestamp
, delivery.recipients[1] as deliveryrecipient
, open.ipaddress as openipaddress
, open.timestamp as opentimestamp
, open.userAgent as openuseragent
, bounce.bounceType as bouncebounceType
, bounce.bouncesubtype as bouncebouncesubtype
, bounce.feedbackid as bouncefeedbackid
, bounce.timestamp as bouncetimestamp
, bounce.reportingMTA as bouncereportingmta
, click.ipAddress as clickipaddress
, click.timestamp as clicktimestamp
, click.userAgent as clickuseragent
, click.link as clicklink
, complaint.timestamp as complainttimestamp
, complaint.userAgent as complaintuseragent
, complaint.complaintFeedbackType as complaintcomplaintfeedbacktype
, complaint.arrivalDate as complaintarrivaldate
, reject.reason as rejectreason
FROM
legacy_sesmaster
QUERY
}