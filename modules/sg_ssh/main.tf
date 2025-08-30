module "security_group" {
  source      = "../security_group"
  name        = "${var.project_name}-ecs-instance"
  description = "Security group for ECS instances - SSH access and ECS agent communication"
  vpc_id      = var.vpc_id

  ingress_rules = [
    {
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = ["your-office-ip/32" , "your-office-ip-2/32"]
    },
        {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["your-office-ip/32" , "your-office-ip-2/32"]
    },
    {
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      security_groups = var.bastion_security_group_ids
    },
    {
      from_port   = 32768
      to_port     = 65535
      protocol    = "tcp"
      cidr_blocks = ["10.4.0.0/16"]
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
