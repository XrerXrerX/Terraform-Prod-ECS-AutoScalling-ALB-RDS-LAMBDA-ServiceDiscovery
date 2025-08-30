variable "domain_name" {
  description = "Domain name untuk Route 53 hosted zone"
  type        = string
}

variable "alb_dns_name" {
  description = "DNS name dari Application Load Balancer"
  type        = string
}

variable "alb_zone_id" {
  description = "Zone ID dari Application Load Balancer"
  type        = string
}

variable "create_app_subdomain" {
  description = "Apakah ingin membuat subdomain app"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags untuk resources"
  type        = map(string)
}

variable "use_existing_zone" {
  description = "Apakah menggunakan hosted zone yang sudah ada (untuk Cloudflare)"
  type        = bool
  default     = false
}
