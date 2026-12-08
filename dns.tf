resource "aws_route53_zone" "noiseoverip_com" {
  name = "noiseoverip.com"
}

resource "aws_route53_record" "noiseoverip_com_A" {
  zone_id = aws_route53_zone.noiseoverip_com.zone_id
  name    = "noiseoverip.com"
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.noiseoverip_com.domain_name
    zone_id                = aws_cloudfront_distribution.noiseoverip_com.hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "noiseoverip_com_AAAA" {
  zone_id = aws_route53_zone.noiseoverip_com.zone_id
  name    = "noiseoverip.com"
  type    = "AAAA"

  alias {
    name                   = aws_cloudfront_distribution.noiseoverip_com.domain_name
    zone_id                = aws_cloudfront_distribution.noiseoverip_com.hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "noiseoverip_com_MX" {
  zone_id = aws_route53_zone.noiseoverip_com.zone_id
  name    = "noiseoverip.com"
  type    = "MX"
  ttl     = 604800
  records = [
    "1  aspmx.l.google.com",
    "5  alt1.aspmx.l.google.com",
    "5  alt2.aspmx.l.google.com",
    "10 alt3.aspmx.l.google.com",
    "10 alt4.aspmx.l.google.com",
  ]
}

resource "aws_route53_record" "noiseoverip_com_TXT" {
  for_each = {
    "noiseoverip.com"        = "v=spf1 include:_spf.google.com ~all"
    "_dmarc.noiseoverip.com" = "v=DMARC1; p=none"
  }

  zone_id = aws_route53_zone.noiseoverip_com.zone_id
  name    = each.key
  type    = "TXT"
  ttl     = 3600
  records = [each.value]
}

resource "namecheap_domain_records" "noiseoverip_NS" {
  domain      = "noiseoverip.com"
  nameservers = aws_route53_zone.noiseoverip_com.name_servers
}
