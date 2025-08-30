output "hosted_zone_id" {
  description = "ID dari Route 53 hosted zone"
  value       = var.use_existing_zone ? "" : aws_route53_zone.main[0].zone_id
}

output "name_servers" {
  description = "Name servers untuk domain"
  value       = var.use_existing_zone ? [] : aws_route53_zone.main[0].name_servers
}

output "domain_name" {
  description = "Domain name"
  value       = var.domain_name
}
