resource "aws_ecs_cluster" "this" {
  name = var.name

  setting {
    name  = "containerInsights"
    value = "enabled"
  }
}

# ─────────────────────────────────────────────────────────────
# ECS CAPACITY PROVIDER FOR EC2 AUTOSCALING
# ─────────────────────────────────────────────────────────────

# Capacity Provider untuk EC2 instances
resource "aws_ecs_capacity_provider" "ec2" {
  name = "${var.name}-ec2-capacity-provider"

  auto_scaling_group_provider {
    auto_scaling_group_arn         = var.autoscaling_group_arn
    managed_termination_protection = "DISABLED"  # Changed from ENABLED for easier destroy

    managed_scaling {
      maximum_scaling_step_size = 1
      minimum_scaling_step_size = 1
      status                    = "ENABLED"
      target_capacity           = 85  # Optimized untuk distribusi 2 tasks per instance
    }
  }

  depends_on = [aws_ecs_cluster.this]
}

# Update cluster untuk menggunakan EC2 capacity provider
resource "aws_ecs_cluster_capacity_providers" "this" {
  cluster_name = aws_ecs_cluster.this.name

  capacity_providers = [
    aws_ecs_capacity_provider.ec2.name
  ]

  default_capacity_provider_strategy {
    base              = 1
    weight            = 100
    capacity_provider = aws_ecs_capacity_provider.ec2.name
  }

  depends_on = [aws_ecs_capacity_provider.ec2]
}
