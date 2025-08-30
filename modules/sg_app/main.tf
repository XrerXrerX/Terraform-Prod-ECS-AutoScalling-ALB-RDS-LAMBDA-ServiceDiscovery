module "security_group" {
  source      = "../security_group"
  name        = "${var.project_name}-app"
  description = "Security group for Laravel App - Allow access from Nginx only"
  vpc_id      = var.vpc_id
  
  ingress_rules = [
    {
      from_port       = 9000
      to_port         = 9000
      protocol        = "tcp"
      security_groups = var.nginx_sg_ids
    },
    {
      from_port       = 8080
      to_port         = 8080
      protocol        = "tcp"
      security_groups = var.nginx_sg_ids
    },
    {
      from_port       = 5173
      to_port         = 5173
      protocol        = "tcp"
      security_groups = var.nginx_sg_ids
    },
    {
      from_port       = 8071
      to_port         = 8071
      protocol        = "tcp"
      security_groups = var.nginx_sg_ids
    },
    {
      from_port       = 80
      to_port         = 80
      protocol        = "tcp"
      security_groups = var.nginx_sg_ids
    }
  ]
  
  egress_rules = [
    {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]
  
  tags = var.tags
}
