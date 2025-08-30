output "arn" {
  value = aws_service_discovery_private_dns_namespace.this.arn
}

output "name" {
  value = aws_service_discovery_private_dns_namespace.this.name
}

output "app_registry_arn" {
  value = aws_service_discovery_service.app.arn
}

output "mysql_registry_arn" {
  value = aws_service_discovery_service.mysql.arn
}

output "nginx_registry_arn" {
  value = aws_service_discovery_service.nginx.arn
}

output "phpmyadmin_registry_arn" {
  value = aws_service_discovery_service.phpmyadmin.arn
}
