resource "aws_acm_certificate" "backend" {
  domain_name       = "api-wortise.maximokugler.com.ar"
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "article-management-certificate"
  }
}

resource "aws_acm_certificate_validation" "backend" {
  certificate_arn = aws_acm_certificate.backend.arn
}