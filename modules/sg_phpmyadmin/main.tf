module "security_group" {
  source      = "../security_group"
  name        = "${var.project_name}-phpmyadmin"
  description = "Security group for PHPMyAdmin - Allow access from Nginx only"
  vpc_id      = var.vpc_id
  
  ingress_rules = [
    {
      from_port       = 80
      to_port         = 80
      protocol        = "tcp"
      security_groups = var.nginx_sg_ids
    },
    {
      from_port       = 80
      to_port         = 80
      protocol        = "tcp"
      cidr_blocks     = ["10.4.0.0/16"]  # Allow from VPC CIDR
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
