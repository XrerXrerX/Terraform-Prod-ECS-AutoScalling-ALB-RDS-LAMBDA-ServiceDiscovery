# =============================================================================
# PHPMYADMIN INSTANCE MODULE VARIABLES
# =============================================================================

variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where the instance will be created"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID where the instance will be created"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.small"
}

variable "key_name" {
  description = "Name of the SSH key pair"
  type        = string
}

variable "root_volume_size" {
  description = "Size of the root volume in GB"
  type        = number
  default     = 20
}

variable "rds_endpoint" {
  description = "RDS MySQL endpoint"
  type        = string
}

variable "db_username" {
  description = "Database username"
  type        = string
  default     = "ld_hijau_user"
}

variable "db_password" {
  description = "Database password"
  type        = string
  default     = "secret123"
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = "ld_hijau_db"
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
