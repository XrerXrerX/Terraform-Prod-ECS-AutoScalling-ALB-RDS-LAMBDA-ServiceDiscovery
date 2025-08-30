variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "security_group_id" {
  type = string
}

variable "tags" {
  type = map(string)
}

variable "ssl_certificate_arn" {
  type        = string
  description = "ARN of the SSL certificate for HTTPS listener"
}