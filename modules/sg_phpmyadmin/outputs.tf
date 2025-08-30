output "sg_id" {
  description = "ID of the phpmyadmin security group"
  value       = module.security_group.sg_id
}

output "id" {
  description = "ID of the phpmyadmin security group (alias)"
  value       = module.security_group.id
}
