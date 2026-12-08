resource "aws_acm_certificate" "noiseoverip_com" {
  provider = aws.us-east-1

  domain_name       = "noiseoverip.com"
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "noiseoverip_com_acm_validation" {
  for_each = {
    for dvo in aws_acm_certificate.noiseoverip_com.domain_validation_options : dvo.domain_name => dvo
  }

  zone_id         = aws_route53_zone.noiseoverip_com.zone_id
  name            = each.value.resource_record_name
  type            = each.value.resource_record_type
  records         = [each.value.resource_record_value]
  ttl             = 60
  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "noiseoverip_com" {
  provider = aws.us-east-1

  certificate_arn         = aws_acm_certificate.noiseoverip_com.arn
  validation_record_fqdns = [for r in aws_route53_record.noiseoverip_com_acm_validation : r.fqdn]
}
