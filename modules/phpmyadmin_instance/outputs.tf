# =============================================================================
# PHPMYADMIN INSTANCE MODULE OUTPUTS
# =============================================================================

output "instance_id" {
  description = "ID of the phpMyAdmin EC2 instance"
  value       = aws_instance.phpmyadmin.id
}

output "public_ip" {
  description = "Public IP address of the phpMyAdmin instance"
  value       = aws_eip.phpmyadmin.public_ip
}

output "private_ip" {
  description = "Private IP address of the phpMyAdmin instance"
  value       = aws_instance.phpmyadmin.private_ip
}

output "security_group_id" {
  description = "ID of the phpMyAdmin security group"
  value       = aws_security_group.phpmyadmin.id
}

output "phpmyadmin_url" {
  description = "URL to access phpMyAdmin"
  value       = "http://${aws_eip.phpmyadmin.public_ip}/phpmyadmin"
}

output "ssh_command" {
  description = "SSH command to connect to phpMyAdmin instance"
  value       = "ssh -i ${var.key_name}.pem ubuntu@${aws_eip.phpmyadmin.public_ip}"
}
