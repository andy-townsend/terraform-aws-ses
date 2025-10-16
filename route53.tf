#####
# SPF Records
#####

resource "aws_route53_record" "spf_mail_from" {
  provider = aws.networking
  count    = var.enable_spf_mail_from_record ? 1 : 0

  zone_id = var.zone_id
  name    = aws_ses_domain_mail_from.main.mail_from_domain
  type    = "TXT"
  ttl     = "600"
  records = [var.spf_txt_record]
}

resource "aws_route53_record" "legacy_spf_mail_from" {
  provider = aws.legacy-dns
  count    = var.enable_spf_mail_from_record && var.create_legacy_dciq_ses_domains ? 1 : 0

  zone_id = var.legacy_zone_id
  name    = aws_ses_domain_mail_from.legacy_main[0].mail_from_domain
  type    = "TXT"
  ttl     = "600"
  records = [var.spf_txt_record]
}

# Write (or overwrite) the verification TXT record adding the new record to the
# existing records (if it isn't already there)
resource "aws_route53_record" "spf_domain" {
  provider = aws.networking
  count    = var.enable_spf_record ? 1 : 0

  allow_overwrite = true
  zone_id         = var.zone_id
  name            = data.aws_route53_zone.domain.name
  ttl             = 600
  type            = "TXT"
  records         = toset(concat(data.dns_txt_record_set.amazonses_spf_record.records, [var.spf_txt_record]))
  lifecycle {
    prevent_destroy = true
  }
}

# Write (or overwrite) the verification TXT record adding the new record to the
# existing records (if it isn't already there)
resource "aws_route53_record" "legacy_spf_domain" {
  provider = aws.legacy-dns
  count    = var.enable_spf_record && var.create_legacy_dciq_ses_domains ? 1 : 0

  allow_overwrite = true
  zone_id         = var.legacy_zone_id
  name            = data.aws_route53_zone.legacy_domain[0].name
  ttl             = 600
  type            = "TXT"
  records         = toset(concat(data.dns_txt_record_set.legacy_amazonses_spf_record[0].records, [var.spf_txt_record]))
  lifecycle {
    prevent_destroy = true
  }
}


#####
# MX Records
#####
resource "aws_route53_record" "ses_domain_mail_from_mx" {
  provider = aws.networking
  count    = var.enable_from_domain_record ? 1 : 0

  zone_id = var.zone_id
  name    = aws_ses_domain_mail_from.main.mail_from_domain
  type    = "MX"
  ttl     = "600"
  records = concat(["10 feedback-smtp.${data.aws_region.current.name}.amazonses.com"], var.additional_mail_from_records)
}

resource "aws_route53_record" "mx_receive" {
  provider = aws.networking
  count    = var.enable_incoming_email_record ? 1 : 0

  name    = data.aws_route53_zone.domain.name
  zone_id = var.zone_id
  type    = "MX"
  ttl     = "600"
  records = concat(["10 inbound-smtp.${data.aws_region.current.name}.amazonaws.com"], var.additional_incoming_email_records)
}

resource "aws_route53_record" "legacy_ses_domain_mail_from_mx" {
  count    = var.enable_from_domain_record && var.create_legacy_dciq_ses_domains ? 1 : 0
  provider = aws.legacy-dns

  zone_id = var.legacy_zone_id
  name    = aws_ses_domain_mail_from.legacy_main[0].mail_from_domain
  type    = "MX"
  ttl     = "600"
  records = concat(["10 feedback-smtp.${data.aws_region.current.name}.amazonses.com"], var.additional_mail_from_records)
}

resource "aws_route53_record" "legacy_mx_receive" {
  count    = var.enable_incoming_email_record && var.create_legacy_dciq_ses_domains ? 1 : 0
  provider = aws.legacy-dns

  name    = data.aws_route53_zone.legacy_domain[0].name
  zone_id = var.legacy_zone_id
  type    = "MX"
  ttl     = "600"
  records = concat(["10 inbound-smtp.${data.aws_region.current.name}.amazonaws.com"], var.additional_incoming_email_records)
}

#####
# DMARC Records
#####
resource "aws_route53_record" "route_53_dmarc_txt" {
  provider = aws.networking
  count    = var.enable_dmarc_txt_record ? 1 : 0
  zone_id  = var.zone_id
  name     = "_dmarc.${aws_ses_domain_identity.main.domain}"
  type     = "TXT"
  ttl      = "300"
  records = [
    "v=DMARC1;p=none;rua=mailto:team@mydomain.com"
  ]
}

resource "aws_route53_record" "legacy_route_53_dmarc_txt" {
  provider = aws.legacy-dns
  count    = var.enable_dmarc_txt_record && var.create_legacy_dciq_ses_domains ? 1 : 0
  zone_id  = var.legacy_zone_id
  name     = "_dmarc.${aws_ses_domain_identity.legacy_main[0].domain}"
  type     = "TXT"
  ttl      = "300"
  records = [
    "v=DMARC1;p=none;rua=mailto:team@mydomain.com"
  ]
}

#####
# DKIM Records
#####
resource "aws_route53_record" "ses_dkim_record" {
  provider = aws.networking
  count    = var.enable_dkim_record ? 3 : 0

  zone_id = var.zone_id
  name    = "${element(aws_ses_domain_dkim.main.dkim_tokens, count.index)}._domainkey.${aws_ses_domain_identity.main.domain}"
  type    = "CNAME"
  ttl     = "600"
  records = ["${element(aws_ses_domain_dkim.main.dkim_tokens, count.index)}.dkim.amazonses.com"]
}

resource "aws_route53_record" "legacy_ses_dkim_record" {
  provider = aws.legacy-dns
  count    = var.enable_dkim_record && var.create_legacy_dciq_ses_domains ? 3 : 0

  zone_id = var.legacy_zone_id
  name    = "${element(aws_ses_domain_dkim.legacy_main[0].dkim_tokens, count.index)}._domainkey.${aws_ses_domain_identity.legacy_main[0].domain}"
  type    = "CNAME"
  ttl     = "600"
  records = ["${element(aws_ses_domain_dkim.legacy_main[0].dkim_tokens, count.index)}.dkim.amazonses.com"]
}

