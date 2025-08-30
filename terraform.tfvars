aws_region     = "ap-southeast-1"
aws_access_key = "your-access-key"
aws_secret_key = "your-secret-key"

project_name   = "ld-hijau"
environment    = "dev"
vpc_cidr       = "10.4.0.0/16"
azs            = ["ap-southeast-1a", "ap-southeast-1b"]
key_name = "your-key-sever-pem"

image_syair      = "your-user/your-image:1.0"
image_mysql      = "mysql:8.0"
image_phpmyadmin = "phpmyadmin/phpmyadmin"
image_nginx      = "your-user/your-image:nginx-1.0"

db_name           = "ld_hijau"
db_user           = "ld_hijau_user"
db_password       = "secret123"
db_root_password  = "secret123"

tags = {
  Project = "ld-hijau"
  Env     = "dev"
}

# Replace this with your actual SSL certificate ARN from AWS Certificate Manager
ssl_certificate_arn = "your-cert-arn"

# Domain configuration - Ganti dengan domain Anda
domain_name = "ecsfirst.your-domain"

# Cloudflare configuration
use_cloudflare = true

# ─────────────────────────────────────────────────────────────
# AUTOSCALING CONFIGURATION
# ─────────────────────────────────────────────────────────────
autoscaling_min_size         = 1
autoscaling_max_size         = 5
autoscaling_desired_capacity = 1

# ─────────────────────────────────────────────────────────────
# LIFECYCLE MONITOR CONFIGURATION
# ─────────────────────────────────────────────────────────────
lifecycle_monitor_log_suffix = "v1"