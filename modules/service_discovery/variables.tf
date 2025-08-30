variable "namespace" {
  description = "The DNS namespace, like service.local"
  type        = string
}

variable "description" {
  description = "Namespace description"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where namespace will be created"
  type        = string
}