resource "aws_cloudfront_function" "noiseoverip_com_urlrouter" {
  name    = "noiseoverip_com-urlrouter"
  runtime = "cloudfront-js-2.0"
  code    = file("${path.module}/url_router.js")
}

data "aws_cloudfront_cache_policy" "caching_optimized" {
  name = "Managed-CachingOptimized"
}

resource "aws_cloudfront_response_headers_policy" "noiseoverip_com" {
  name = "noiseoverip_com-security-headers"

  security_headers_config {
    strict_transport_security {
      access_control_max_age_sec = 31536000
      override                   = true
    }

    content_type_options {
      override = true
    }

    referrer_policy {
      referrer_policy = "strict-origin-when-cross-origin"
      override        = true
    }
  }
}

resource "aws_cloudfront_origin_access_control" "noiseoverip_com" {
  name                              = "noiseoverip.com"
  description                       = "Origin Access Control for the noiseoverip.com bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "noiseoverip_com" {
  enabled = true
  comment = "noiseoverip.com"
  aliases = ["noiseoverip.com"]

  http_version    = "http2and3"
  is_ipv6_enabled = true

  origin {
    origin_id                = "s3"
    domain_name              = aws_s3_bucket.noiseoverip_com.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.noiseoverip_com.id
  }

  default_cache_behavior {
    allowed_methods = ["GET", "HEAD", "OPTIONS"]
    cached_methods  = ["GET", "HEAD"]

    target_origin_id       = "s3"
    compress               = true
    viewer_protocol_policy = "redirect-to-https"
    cache_policy_id        = data.aws_cloudfront_cache_policy.caching_optimized.id

    response_headers_policy_id = aws_cloudfront_response_headers_policy.noiseoverip_com.id

    function_association {
      event_type   = "viewer-request"
      function_arn = aws_cloudfront_function.noiseoverip_com_urlrouter.arn
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate_validation.noiseoverip_com.certificate_arn
    minimum_protocol_version = "TLSv1.2_2021"
    ssl_support_method       = "sni-only"
  }
}

resource "aws_s3_bucket_policy" "noiseoverip_bucket" {
  bucket = aws_s3_bucket.noiseoverip_com.id
  policy = <<EOF
  {
    "Version": "2012-10-17",
    "Statement": [
      {
        "Effect": "Deny",
        "Action": "s3:*",
        "Resource": [
          "${aws_s3_bucket.noiseoverip_com.arn}",
          "${aws_s3_bucket.noiseoverip_com.arn}/*"
        ],
        "Principal": "*",
        "Condition": {
          "Bool": {
            "aws:SecureTransport": "false"
          }
        }
      },

      {
        "Effect": "Allow",
        "Action": "s3:GetObject",
        "Resource": "${aws_s3_bucket.noiseoverip_com.arn}/*",
        "Principal": {
          "Service": "cloudfront.amazonaws.com"
        },
        "Condition": {
          "StringEquals": {
            "AWS:SourceArn": "${aws_cloudfront_distribution.noiseoverip_com.arn}"
          }
        }
      },

      {
        "Effect": "Allow",
        "Action": "s3:ListBucket",
        "Resource": "${aws_s3_bucket.noiseoverip_com.arn}",
        "Principal": {
          "Service": "cloudfront.amazonaws.com"
        },
        "Condition": {
          "StringEquals": {
            "AWS:SourceArn": "${aws_cloudfront_distribution.noiseoverip_com.arn}"
          }
        }
      }
    ]
  }
  EOF
}

resource "aws_s3_bucket" "noiseoverip_com" {
  bucket = "noiseoverip.com"
}

resource "aws_s3_bucket_public_access_block" "noiseoverip_com" {
  bucket = aws_s3_bucket.noiseoverip_com.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
