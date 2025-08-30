output "sg_id" {
  description = "ID of the app security group"
  value       = module.security_group.sg_id
}

output "id" {
  description = "ID of the app security group (alias)"
  value       = module.security_group.id
}
