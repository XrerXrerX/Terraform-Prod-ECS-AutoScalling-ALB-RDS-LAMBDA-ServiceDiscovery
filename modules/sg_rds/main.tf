module "security_group" {
  source      = "../security_group"
  name        = "${var.project_name}-rds"
  description = "Security group for RDS MySQL - Allow access from app and phpmyadmin only"
  vpc_id      = var.vpc_id
  
  ingress_rules = [
    {
      from_port       = 3306
      to_port         = 3306
      protocol        = "tcp"
      security_groups = concat(var.app_sg_ids, var.phpmyadmin_sg_ids)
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
