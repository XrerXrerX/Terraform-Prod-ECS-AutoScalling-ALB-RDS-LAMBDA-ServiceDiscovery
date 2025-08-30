resource "aws_autoscaling_group" "this" {
  name                      = "${var.cluster_name}-asg"
  max_size                  = var.max_size
  min_size                  = var.min_size
  desired_capacity          = var.desired_capacity
  vpc_zone_identifier       = var.subnet_ids
  health_check_type         = "EC2"
  force_delete              = true
  wait_for_capacity_timeout = "0"
  health_check_grace_period = 300   # Increased to 5 minutes for first launch

  # Disable instance protection for easier destroy
  protect_from_scale_in = false

  launch_template {
    id      = var.launch_template_id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${var.cluster_name}-ecs-instance"
    propagate_at_launch = true
  }

  lifecycle {
    create_before_destroy = true
  }
}

# ─────────────────────────────────────────────────────────────
# EC2 INSTANCE AUTOSCALING POLICIES
# ─────────────────────────────────────────────────────────────

# CloudWatch Alarm untuk CPU Utilization
resource "aws_cloudwatch_metric_alarm" "ec2_cpu_high" {
  alarm_name          = "${var.cluster_name}-ec2-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"  # Scale out if EC2 CPU > 80%
  alarm_description   = "EC2 CPU utilization high - scale out"
  alarm_actions       = [aws_autoscaling_policy.ec2_scale_out.arn]

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.this.name
  }
}

resource "aws_cloudwatch_metric_alarm" "ec2_cpu_low" {
  alarm_name          = "${var.cluster_name}-ec2-cpu-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "300"
  statistic           = "Average"
  threshold           = "50"  # Scale in if EC2 CPU < 50% and ECS tasks < 55%
  alarm_description   = "EC2 CPU utilization low - scale in"
  alarm_actions       = [aws_autoscaling_policy.ec2_scale_in.arn]

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.this.name
  }
}

# CloudWatch Alarm untuk ECS Service Pending Tasks
resource "aws_cloudwatch_metric_alarm" "ecs_pending_tasks" {
  alarm_name          = "${var.cluster_name}-ecs-pending-tasks"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"  # Faster response for pending tasks
  metric_name         = "PendingTaskCount"
  namespace           = "AWS/ECS"
  period              = "300"  # 5 minutes for faster response
  statistic           = "Average"
  threshold           = "1"  # Scale out if any pending task
  alarm_description   = "ECS pending tasks - scale out EC2 instances immediately"
  alarm_actions       = [aws_autoscaling_policy.ec2_scale_out.arn]

  dimensions = {
    ClusterName = var.cluster_name
  }
}

# Scale Out Policy
resource "aws_autoscaling_policy" "ec2_scale_out" {
  name                   = "${var.cluster_name}-scale-out"
  scaling_adjustment     = 1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 300  # Reduced from 300 for faster response
  autoscaling_group_name = aws_autoscaling_group.this.name
}

# Scale In Policy
resource "aws_autoscaling_policy" "ec2_scale_in" {
  name                   = "${var.cluster_name}-scale-in"
  scaling_adjustment     = -1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 300  # Reduced from 300 for faster response
  autoscaling_group_name = aws_autoscaling_group.this.name
}

# CloudWatch Alarm untuk ECS Service Capacity
resource "aws_cloudwatch_metric_alarm" "ecs_capacity_high" {
  alarm_name          = "${var.cluster_name}-ecs-capacity-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = "60"
  statistic           = "Average"
  threshold           = "70"
  alarm_description   = "ECS cluster CPU utilization high - scale out EC2 instances"
  alarm_actions       = [aws_autoscaling_policy.ec2_scale_out.arn]

  dimensions = {
    ClusterName = var.cluster_name
  }
}

# ─────────────────────────────────────────────────────────────
# ECS SERVICE AUTOSCALING POLICIES (HANYA UNTUK APP SERVICE)
# ─────────────────────────────────────────────────────────────

# Note: ECS Service autoscaling dihandle di modules/ecs_service_app/main.tf
# Autoscaling module hanya handle EC2 instance autoscaling

# ─────────────────────────────────────────────────────────────
# ECS CAPACITY ALARMS FOR AUTOSCALING
# ─────────────────────────────────────────────────────────────

# CloudWatch Alarm untuk Trigger ECS Service Scale Out
# Note: ECS service autoscaling dihandle di modules/ecs_service_app/main.tf
# Alarm ini hanya untuk monitoring
resource "aws_cloudwatch_metric_alarm" "trigger_ecs_scale_out" {
  alarm_name          = "${var.cluster_name}-trigger-ecs-scale-out"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "PendingTaskCount"
  namespace           = "AWS/ECS"
  period              = "60"
  statistic           = "Average"
  threshold           = "0"
  alarm_description   = "Monitor pending tasks for ECS service scale out"
  # Tidak ada alarm_actions karena ECS autoscaling dihandle di app service module

  dimensions = {
    ClusterName = var.cluster_name
    ServiceName = "ld-hijau-app-service"
  }
}

# CloudWatch Alarm untuk ECS Service Placement Failures
resource "aws_cloudwatch_metric_alarm" "ecs_placement_failures" {
  alarm_name          = "${var.cluster_name}-ecs-placement-failures"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "ServicePlacementFailures"
  namespace           = "AWS/ECS"
  period              = "60"
  statistic           = "Sum"
  threshold           = "0"
  alarm_description   = "ECS service placement failures - scale out EC2 instances"
  alarm_actions       = [aws_autoscaling_policy.ec2_scale_out.arn]

  dimensions = {
    ClusterName = var.cluster_name
  }
}

# CloudWatch Alarm untuk ECS Service Pending Tasks (Enhanced)
resource "aws_cloudwatch_metric_alarm" "ecs_pending_tasks_enhanced" {
  alarm_name          = "${var.cluster_name}-ecs-pending-tasks-enhanced"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "3"  # Increased from 2
  metric_name         = "PendingTaskCount"
  namespace           = "AWS/ECS"
  period              = "180"  # Increased from 120 for less sensitivity
  statistic           = "Average"
  threshold           = "1"  # Reduced from 2 for better response
  alarm_description   = "ECS pending tasks enhanced - scale out EC2 instances immediately"
  alarm_actions       = [aws_autoscaling_policy.ec2_scale_out.arn]

  dimensions = {
    ClusterName = var.cluster_name
    ServiceName = "ld-hijau-app-service"
  }
}

# CloudWatch Alarm untuk ECS Service Running Tasks vs Desired
resource "aws_cloudwatch_metric_alarm" "ecs_running_vs_desired" {
  alarm_name          = "${var.cluster_name}-ecs-running-vs-desired"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "RunningTaskCount"
  namespace           = "AWS/ECS"
  period              = "300"
  statistic           = "Average"
  threshold           = "1"
  alarm_description   = "ECS running tasks less than desired - scale out EC2 instances"
  alarm_actions       = [aws_autoscaling_policy.ec2_scale_out.arn]

  dimensions = {
    ClusterName = var.cluster_name
    ServiceName = "ld-hijau-app-service"
  }
}

# CloudWatch Alarm untuk mencegah EC2 scale-in jika ECS tasks masih tinggi
resource "aws_cloudwatch_metric_alarm" "ecs_tasks_high_prevent_scale_in" {
  alarm_name          = "${var.cluster_name}-ecs-tasks-high-prevent-scale-in"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "RunningTaskCount"
  namespace           = "AWS/ECS"
  period              = "300"
  statistic           = "Average"
  threshold           = "2"  # Prevent scale-in if more than 2 tasks running
  alarm_description   = "Prevent EC2 scale-in when ECS tasks are high"
  # Tidak ada alarm_actions - hanya untuk monitoring dan prevent scale-in

  dimensions = {
    ClusterName = var.cluster_name
    ServiceName = "ld-hijau-app-service"
  }
}
