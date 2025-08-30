output "sg_id" {
  description = "Security group ID for RDS"
  value       = module.security_group.sg_id
}

output "sg_arn" {
  description = "Security group ARN for RDS"
  value       = module.security_group.sg_arn
}
