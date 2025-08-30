# ─────────────────────────────────────────────────────────────
# RDS MYSQL INSTANCE
# ─────────────────────────────────────────────────────────────

# RDS Subnet Group
resource "aws_db_subnet_group" "this" {
  name       = "${var.project_name}-rds-subnet-group"
  subnet_ids = var.subnet_ids
  
  tags = merge(var.tags, {
    Name = "${var.project_name}-rds-subnet-group"
  })
}

# RDS Parameter Group
resource "aws_db_parameter_group" "this" {
  family = "mysql8.0"
  name   = "${var.project_name}-mysql-params"
  
  parameter {
    name  = "character_set_server"
    value = "utf8mb4"
  }
  
  parameter {
    name  = "character_set_client"
    value = "utf8mb4"
  }
  
  tags = var.tags
}

# RDS Instance
resource "aws_db_instance" "this" {
  identifier = "${var.project_name}-mysql"
  
  # Engine configuration
  engine         = "mysql"
  engine_version = "8.0.42"
  instance_class = var.instance_class
  
  # Storage configuration
  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = "gp2"
  storage_encrypted     = true
  
  # Database configuration
  db_name  = var.db_name
  username = var.db_username
  password = var.db_password
  port     = 3306
  
  # Network configuration
  vpc_security_group_ids = [var.security_group_id]
  db_subnet_group_name   = aws_db_subnet_group.this.name
  publicly_accessible    = false
  multi_az               = var.multi_az
  
  # Backup configuration
  backup_retention_period = var.backup_retention_period
  backup_window          = "03:00-04:00"
  maintenance_window     = "sun:04:00-sun:05:00"
  
  # Performance configuration
  parameter_group_name = aws_db_parameter_group.this.name
  
  # Monitoring
  monitoring_interval = 0  # Disabled for development to save cost
  # monitoring_role_arn = aws_iam_role.rds_monitoring.arn  # Commented out
  
  # Development Monitoring - Basic monitoring (FREE) is sufficient

  
  # Deletion protection and snapshot configuration based on environment
  deletion_protection = var.environment == "prod" ? true : var.deletion_protection
  
  # For dev environment: skip final snapshot to allow easy deletion
  # For prod environment: create final snapshot with timestamp
  skip_final_snapshot = var.environment == "dev" ? true : false
  final_snapshot_identifier = var.environment == "dev" ? null : "${var.project_name}-mysql-final-snapshot-${formatdate("YYYY-MM-DD-HH-mm", timestamp())}"
  
  tags = merge(var.tags, {
    Name = "${var.project_name}-mysql"
    Environment = var.environment
  })
}

# IAM Role for RDS Enhanced Monitoring
resource "aws_iam_role" "rds_monitoring" {
  name = "${var.project_name}-rds-monitoring-role"
  
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "monitoring.rds.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "rds_monitoring" {
  role       = aws_iam_role.rds_monitoring.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

# CloudWatch Log Group for RDS
resource "aws_cloudwatch_log_group" "rds_logs" {
  name              = "/aws/rds/instance/${aws_db_instance.this.identifier}"
  retention_in_days = 7
  
  tags = var.tags
}
