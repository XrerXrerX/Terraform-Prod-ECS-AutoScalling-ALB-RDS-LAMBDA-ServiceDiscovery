output "instance_profile_name" {
  value = aws_iam_instance_profile.ecs_instance_profile.name
}

output "instance_profile_arn" {
  description = "ARN of the IAM instance profile"
  value       = aws_iam_instance_profile.ecs_instance_profile.arn
}

output "role_name" {
  description = "Name of the IAM role"
  value       = aws_iam_role.ecs_instance_role.name
}

output "role_arn" {
  description = "ARN of the IAM role"
  value       = aws_iam_role.ecs_instance_role.arn
}

output "ecs_task_execution_role_arn" {
  description = "ARN of the ECS task execution role"
  value       = aws_iam_role.ecs_task_execution_role.arn
}

output "ecs_task_role_arn" {
  description = "ARN of the ECS task role"
  value       = aws_iam_role.ecs_task_role.arn
} 