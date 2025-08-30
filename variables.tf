variable "aws_region" {}
variable "aws_access_key" {}
variable "aws_secret_key" {}
variable "project_name" {}
variable "vpc_cidr" {}
variable "azs" {
  type = list(string)
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
  default     = "dev"
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "image_syair" {}
variable "image_mysql" {}
variable "image_phpmyadmin" {}
variable "image_nginx" {}

variable "db_name" {}
variable "db_user" {}
variable "db_password" {}
variable "db_root_password" {}

variable "tags" {
  type = map(string)
}

variable "key_name" {}

variable "ssl_certificate_arn" {
  description = "ARN of the SSL certificate for HTTPS listener"
  type        = string
}

variable "domain_name" {
  description = "Domain name untuk aplikasi Laravel"
  type        = string
  default     = ""
}

variable "use_cloudflare" {
  description = "Apakah menggunakan Cloudflare untuk DNS management"
  type        = bool
  default     = false
}

# ─────────────────────────────────────────────────────────────
# AUTOSCALING CONFIGURATION
# ─────────────────────────────────────────────────────────────
variable "autoscaling_min_size" {
  description = "Minimum number of instances in the autoscaling group"
  type        = number
  default     = 1
}

variable "autoscaling_max_size" {
  description = "Maximum number of instances in the autoscaling group"
  type        = number
  default     = 5
}

variable "autoscaling_desired_capacity" {
  description = "Desired number of instances in the autoscaling group"
  type        = number
  default     = 1
}

# ─────────────────────────────────────────────────────────────
# LIFECYCLE MONITOR CONFIGURATION
# ─────────────────────────────────────────────────────────────
variable "lifecycle_monitor_log_suffix" {
  description = "Suffix for CloudWatch log group name to avoid conflicts"
  type        = string
  default     = "v1"
}

