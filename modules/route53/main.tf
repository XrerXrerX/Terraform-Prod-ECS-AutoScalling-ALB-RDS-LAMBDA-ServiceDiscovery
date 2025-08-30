# Route 53 Hosted Zone (hanya jika tidak menggunakan Cloudflare)
resource "aws_route53_zone" "main" {
  count = var.use_existing_zone ? 0 : 1
  name  = var.domain_name
  tags  = var.tags
}

# A Record untuk domain utama (hanya jika tidak menggunakan Cloudflare)
resource "aws_route53_record" "main" {
  count  = var.use_existing_zone ? 0 : 1
  zone_id = aws_route53_zone.main[0].zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = var.alb_dns_name
    zone_id                = var.alb_zone_id
    evaluate_target_health = true
  }
}

# A Record untuk www subdomain (hanya jika tidak menggunakan Cloudflare)
resource "aws_route53_record" "www" {
  count  = var.use_existing_zone ? 0 : 1
  zone_id = aws_route53_zone.main[0].zone_id
  name    = "www.${var.domain_name}"
  type    = "A"

  alias {
    name                   = var.alb_dns_name
    zone_id                = var.alb_zone_id
    evaluate_target_health = true
  }
}

# A Record untuk subdomain app (hanya jika tidak menggunakan Cloudflare)
resource "aws_route53_record" "app" {
  count   = var.use_existing_zone ? 0 : (var.create_app_subdomain ? 1 : 0)
  zone_id = aws_route53_zone.main[0].zone_id
  name    = "app.${var.domain_name}"
  type    = "A"

  alias {
    name                   = var.alb_dns_name
    zone_id                = var.alb_zone_id
    evaluate_target_health = true
  }
}
