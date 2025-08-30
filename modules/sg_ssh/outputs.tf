output "sg_id" {
  description = "ID of the ssh security group"
  value       = module.security_group.sg_id
}

output "id" {
  description = "ID of the ssh security group (alias)"
  value       = module.security_group.id
}
