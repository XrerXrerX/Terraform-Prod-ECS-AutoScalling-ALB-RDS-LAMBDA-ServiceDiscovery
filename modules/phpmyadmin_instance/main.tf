# =============================================================================
# PHPMYADMIN UBUNTU INSTANCE MODULE
# =============================================================================

# Ubuntu AMI ID untuk phpMyAdmin
locals {
  ubuntu_ami_id = "your-ami" # Custom Ubuntu AMI
}

# Security Group untuk phpMyAdmin
resource "aws_security_group" "phpmyadmin" {
  name_prefix = "${var.project_name}-phpmyadmin-"
  vpc_id      = var.vpc_id

  # SSH access
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "SSH access"
  }

  # HTTP access untuk phpMyAdmin
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP access for phpMyAdmin"
  }

  # HTTPS access (optional)
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTPS access for phpMyAdmin"
  }

  # Outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-phpmyadmin-sg"
  })
}

# EC2 Instance untuk phpMyAdmin
resource "aws_instance" "phpmyadmin" {
  ami                    = local.ubuntu_ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.phpmyadmin.id]
  subnet_id              = var.subnet_id

  # User data untuk setup phpMyAdmin
  user_data = templatefile("${path.module}/user_data.sh", {
    rds_endpoint = var.rds_endpoint
    db_username  = var.db_username
    db_password  = var.db_password
    db_name      = var.db_name
  })

  # Root volume
  root_block_device {
    volume_size = var.root_volume_size
    volume_type = "gp2"
    encrypted   = true
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-phpmyadmin-ecs"
  })

  # Ensure instance is created after security group
  depends_on = [aws_security_group.phpmyadmin]
}

# Elastic IP untuk phpMyAdmin instance
resource "aws_eip" "phpmyadmin" {
  instance = aws_instance.phpmyadmin.id
  domain   = "vpc"

  tags = merge(var.tags, {
    Name = "${var.project_name}-phpmyadmin-eip"
  })
}
