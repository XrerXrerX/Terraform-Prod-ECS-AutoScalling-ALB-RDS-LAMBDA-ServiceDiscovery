# ─────────────────────────────────────────────────────────────
# LIFECYCLE HOOK MONITORING WITH LAMBDA + CLOUDWATCH EVENTS
# ─────────────────────────────────────────────────────────────

# CloudWatch Event Rule untuk trigger setiap 5 menit
resource "aws_cloudwatch_event_rule" "lifecycle_monitor" {
  name                = "${var.project_name}-lifecycle-monitor"
  description         = "Trigger Lambda to monitor ECS lifecycle hooks every 5 minutes"
  schedule_expression = "rate(10 minutes)"
}

# CloudWatch Event Target
resource "aws_cloudwatch_event_target" "lifecycle_monitor" {
  rule      = aws_cloudwatch_event_rule.lifecycle_monitor.name
  target_id = "LifecycleMonitorLambda"
  arn       = aws_lambda_function.lifecycle_monitor.arn
}

# Lambda Permission untuk CloudWatch Events
resource "aws_lambda_permission" "allow_cloudwatch" {
  statement_id  = "AllowExecutionFromCloudWatch"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.lifecycle_monitor.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.lifecycle_monitor.arn
}

# Lambda Function untuk monitoring lifecycle hooks
resource "aws_lambda_function" "lifecycle_monitor" {
  filename         = data.archive_file.lambda_zip.output_path
  function_name    = "${var.project_name}-lifecycle-monitor"
  role            = aws_iam_role.lambda_role.arn
  handler         = "index.handler"
  runtime         = "python3.9"
  timeout         = 120
  memory_size     = 128

  environment {
    variables = {
      ASG_NAME     = var.asg_name
      CLUSTER_NAME = var.cluster_name
      REGION       = var.region
      HOOK_NAME    = "ecs-managed-draining-termination-hook"
    }
  }

  tags = var.tags
}

# IAM Role untuk Lambda
resource "aws_iam_role" "lambda_role" {
  name = "${var.project_name}-lifecycle-monitor-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

# IAM Policy untuk Lambda
resource "aws_iam_role_policy" "lambda_policy" {
  name = "${var.project_name}-lifecycle-monitor-lambda-policy"
  role = aws_iam_role.lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Effect = "Allow"
        Action = [
          "autoscaling:DescribeAutoScalingGroups",
          "autoscaling:CompleteLifecycleAction"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "ecs:ListContainerInstances",
          "ecs:ListTasks",
          "ecs:DescribeTasks"
        ]
        Resource = "*"
      }
    ]
  })
}

# CloudWatch Log Group untuk Lambda
resource "aws_cloudwatch_log_group" "lambda_logs" {
  name              = "/aws/lambda/${aws_lambda_function.lifecycle_monitor.function_name}-${var.log_group_suffix}"
  retention_in_days = 3
}

# Archive file untuk Lambda code
data "archive_file" "lambda_zip" {
  type        = "zip"
  output_path = "${path.module}/lambda_function.zip"
  source {
    content = templatefile("${path.module}/lambda_function.py", {
      asg_name     = var.asg_name
      cluster_name = var.cluster_name
      region       = var.region
      hook_name    = "ecs-managed-draining-termination-hook"
    })
    filename = "index.py"
  }
}

# CloudWatch Alarm untuk monitoring Lambda errors
resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  alarm_name          = "${var.project_name}-lifecycle-monitor-lambda-errors"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "Errors"
  namespace           = "AWS/Lambda"
  period              = "300"
  statistic           = "Sum"
  threshold           = "0"
  alarm_description   = "Lambda function errors for lifecycle monitoring"
  alarm_actions       = var.alarm_actions

  dimensions = {
    FunctionName = aws_lambda_function.lifecycle_monitor.function_name
  }
}

# CloudWatch Alarm untuk monitoring Lambda duration
resource "aws_cloudwatch_metric_alarm" "lambda_duration" {
  alarm_name          = "${var.project_name}-lifecycle-monitor-lambda-duration"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "Duration"
  namespace           = "AWS/Lambda"
  period              = "300"
  statistic           = "Average"
  threshold           = "250000"  # 250 seconds
  alarm_description   = "Lambda function taking too long"
  alarm_actions       = var.alarm_actions

  dimensions = {
    FunctionName = aws_lambda_function.lifecycle_monitor.function_name
  }
}
