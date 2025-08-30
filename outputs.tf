output "vpc_id" {
  value = module.vpc.id
}

output "subnet_ids" {
  value = module.subnet_public.ids
}

output "ecs_cluster_id" {
  value = module.ecs_cluster.id
}

output "app_service_name" {
  value = module.ecs_service_app.service_name
}

output "rds_endpoint" {
  description = "RDS MySQL endpoint"
  value       = module.rds_mysql.rds_endpoint
}

output "rds_address" {
  description = "RDS MySQL address"
  value       = module.rds_mysql.rds_address
}







output "subnet_public_ids" {
  value = module.subnet_public.ids
}

output "subnet_private_ids" {
  value = module.subnet_private.ids
}

output "nat_gateway_id" {
  value = module.subnet_public.nat_gateway_id
}

output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "domain_name" {
  value = var.domain_name != "" ? var.domain_name : "Domain not configured"
}

output "name_servers" {
  value = var.domain_name != "" ? module.route53[0].name_servers : []
  description = "Name servers untuk konfigurasi DNS domain"
}



# ─────────────────────────────────────────────────────────────
# BASTION HOST OUTPUTS
# ─────────────────────────────────────────────────────────────
output "bastion_public_ip" {
  description = "Public IP address of the bastion host"
  value       = module.bastion_host.bastion_public_ip
}

output "bastion_private_ip" {
  description = "Private IP address of the bastion host"
  value       = module.bastion_host.bastion_private_ip
}

# ─────────────────────────────────────────────────────────────
# PHPMYADMIN UBUNTU INSTANCE OUTPUTS
# ─────────────────────────────────────────────────────────────
output "phpmyadmin_instance_id" {
  description = "ID of the phpMyAdmin Ubuntu instance"
  value       = module.phpmyadmin_instance.instance_id
}

output "phpmyadmin_instance_public_ip" {
  description = "Public IP of the phpMyAdmin Ubuntu instance"
  value       = module.phpmyadmin_instance.public_ip
}

output "phpmyadmin_instance_url" {
  description = "URL to access phpMyAdmin on Ubuntu instance"
  value       = module.phpmyadmin_instance.phpmyadmin_url
}

output "phpmyadmin_ssh_command" {
  description = "SSH command to connect to phpMyAdmin Ubuntu instance"
  value       = module.phpmyadmin_instance.ssh_command
}

# ─────────────────────────────────────────────────────────────
# LIFECYCLE MONITORING OUTPUTS
# ─────────────────────────────────────────────────────────────
output "lifecycle_monitor_lambda_arn" {
  description = "ARN of the lifecycle monitoring Lambda function"
  value       = module.lifecycle_monitor.lambda_function_arn
}

output "lifecycle_monitor_lambda_name" {
  description = "Name of the lifecycle monitoring Lambda function"
  value       = module.lifecycle_monitor.lambda_function_name
}

output "lifecycle_monitor_log_group" {
  description = "CloudWatch log group for lifecycle monitoring"
  value       = module.lifecycle_monitor.cloudwatch_log_group_name
}
