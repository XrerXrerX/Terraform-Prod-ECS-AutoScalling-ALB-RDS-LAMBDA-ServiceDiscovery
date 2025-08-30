resource "aws_ecs_task_definition" "this" {
  family                   = "ld-hijau-app"
  requires_compatibilities = ["EC2"]
  network_mode             = "awsvpc"
  execution_role_arn       = var.execution_role_arn
  task_role_arn           = var.task_role_arn

  container_definitions = jsonencode([
    {
      name      = "app"
      image     = var.image_syair
      memory    = 512
      cpu       = 256
      essential = true

      portMappings = [
        { containerPort = 9000 },
        # { containerPort = 8080 },
        # { containerPort = 5173 },
        # { containerPort = 8071 },
        # { containerPort = 80 }
      ]

      environment = [
        { name = "DB_CONNECTION", value = "mysql" },
        { name = "DB_HOST", value = var.db_host },
        { name = "DB_PORT", value = "3306" },
        { name = "DB_DATABASE", value = var.db_name },
        { name = "DB_USERNAME", value = var.db_user },
        { name = "DB_PASSWORD", value = var.db_password }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecs/ld-hijau-app"
          "awslogs-region"        = "ap-southeast-1"
          "awslogs-stream-prefix" = "ecs"
        }
      }
    },
  {
    name      = "nginx"
    image     = var.image_nginx
    memory    = 128
    cpu       = 64
    essential = true
    dependsOn = [
      { containerName = "app", condition = "START" }
    ]
    portMappings = [
      { containerPort = 80 }
    ]

    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = "/ecs/ld-hijau-app"
        "awslogs-region"        = "ap-southeast-1"
        "awslogs-stream-prefix" = "ecs"
      }
    }
  }
  ])
}

# CloudWatch Log Group for App
resource "aws_cloudwatch_log_group" "app_logs" {
  name              = "/ecs/ld-hijau-app"
  retention_in_days = 7
}

resource "aws_ecs_service" "this" {
  name            = "ld-hijau-app-service"
  cluster         = var.cluster_id
  launch_type     = "EC2"
  task_definition = aws_ecs_task_definition.this.arn
  desired_count   = 1

  deployment_minimum_healthy_percent = 50
  deployment_maximum_percent         = 200

  network_configuration {
    subnets         = var.subnet_ids
    security_groups = [var.security_group_id]
    assign_public_ip = false
  }

  service_registries {
    registry_arn = var.service_registry_arn
  }

  load_balancer {
    target_group_arn = var.target_group_arn
    container_name   = "nginx"
    container_port   = 80
  }

  depends_on = [aws_cloudwatch_log_group.app_logs]

  # Hapus placement constraints untuk distribusi optimal
  # Biarkan ECS scheduler mendistribusikan berdasarkan resource availability

  # Lifecycle for easier destroy
  lifecycle {
    create_before_destroy = true
  }
}

# ─────────────────────────────────────────────────────────────
# ECS SERVICE AUTOSCALING
# ─────────────────────────────────────────────────────────────

# CloudWatch Alarm untuk CPU Utilization
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "${aws_ecs_service.this.name}-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = "300"
  statistic           = "Average"
  threshold           = "75"  # Scale up if CPU > 75%
  alarm_description   = "This metric monitors ECS CPU utilization"
  alarm_actions       = [aws_appautoscaling_policy.ecs_cpu_policy.arn]

  dimensions = {
    ClusterName = var.cluster_id
    ServiceName = aws_ecs_service.this.name
  }
}

resource "aws_cloudwatch_metric_alarm" "cpu_low" {
  alarm_name          = "${aws_ecs_service.this.name}-cpu-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = "300"
  statistic           = "Average"
  threshold           = "55"  # Scale down if CPU < 55%
  alarm_description   = "This metric monitors ECS CPU utilization"
  alarm_actions       = [aws_appautoscaling_policy.ecs_cpu_policy.arn]

  dimensions = {
    ClusterName = var.cluster_id
    ServiceName = aws_ecs_service.this.name
  }
}

# Application Auto Scaling Target
resource "aws_appautoscaling_target" "ecs_target" {
  max_capacity       = 5  # Max 5 tasks as requested
  min_capacity       = 1  # Min 1 task
  resource_id        = "service/${var.cluster_id}/${aws_ecs_service.this.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

# Application Auto Scaling Policy
# Konservatif untuk development (production: 300)

resource "aws_appautoscaling_policy" "ecs_cpu_policy" {
  name               = "${aws_ecs_service.this.name}-cpu-autoscaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.ecs_target.resource_id
  scalable_dimension = aws_appautoscaling_target.ecs_target.scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs_target.service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    target_value = 65.0  # Target CPU around 65% (between 55% and 75%)
    scale_in_cooldown  = 300  # 5 minutes cooldown
    scale_out_cooldown = 300  # 5 minutes cooldown
  }
}
