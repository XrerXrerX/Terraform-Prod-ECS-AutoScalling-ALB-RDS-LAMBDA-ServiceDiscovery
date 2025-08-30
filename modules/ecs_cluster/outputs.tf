
output "id" {
  description = "ECS Cluster ARN"
  value       = aws_ecs_cluster.this.id
}

output "name" {
  description = "ECS Cluster name"
  value       = aws_ecs_cluster.this.name
}
