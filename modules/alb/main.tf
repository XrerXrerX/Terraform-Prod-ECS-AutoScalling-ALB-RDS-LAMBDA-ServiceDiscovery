resource "aws_lb" "this" {
  name               = "${var.name}-alb"
  internal           = false
  load_balancer_type = "application"
  subnets            = var.public_subnet_ids
  security_groups    = [var.security_group_id]
  tags               = var.tags
}

# Target group untuk app (nginx)
resource "aws_lb_target_group" "app" {
  name        = "${var.name}-tg-app"
  port        = 80
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = var.vpc_id

  health_check {
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 10
    interval            = 30
    path                = "/health"
    matcher             = "200-399"
    protocol            = "HTTP"
  }

  tags = var.tags
}


# HTTP Listener (redirect ke HTTPS)
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"
    
    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}
resource "aws_lb_listener_rule" "app" {
  listener_arn = aws_lb_listener.http.arn
  priority     = 20

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }

  condition {
    path_pattern {
      values = ["/app1*", "/app1"]
    }
  }
}


# Target group untuk phpmyadmin
resource "aws_lb_target_group" "phpmyadmin" {
  name        = "${var.name}-tg-phpmyadmin"
  port        = 80
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = var.vpc_id

  health_check {
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 10
    interval            = 30
    path                = "/"
    matcher             = "200-399"
    protocol            = "HTTP"
  }

  tags = var.tags
}

# HTTPS listener
resource "aws_lb_listener" "https" {
  count             = var.ssl_certificate_arn != "" ? 1 : 0
  load_balancer_arn = aws_lb.this.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn   = var.ssl_certificate_arn

  default_action {
    type = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}

# Host-based routing untuk phpmyadmin
resource "aws_lb_listener_rule" "phpmyadmin" {
  listener_arn = aws_lb_listener.https[0].arn
  priority     = 10

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.phpmyadmin.arn
  }

  condition {
    host_header {
      values = ["phpmyadmin.your-domain"]
    }
  }
}

# Path-based routing untuk app (root path, lower priority)


# (Opsional) HTTPS path-based rule
# resource "aws_lb_listener_rule" "phpmyadmin_https" {
#   count        = var.ssl_certificate_arn != "" ? 1 : 0
#   listener_arn = aws_lb_listener.https[0].arn
#   priority     = 10

#   action {
#     type             = "forward"
#     target_group_arn = aws_lb_target_group.phpmyadmin.arn
#   }

#   condition {
#     field  = "path-pattern"
#     values = ["/phpmyadmin*", "/phpmyadmin"]
#   }
# }
