variable "project_name" {
  description = "Name of the project for naming convention"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where security group will be created"
  type        = string
}

variable "nginx_sg_ids" {
  description = "List of nginx security group IDs that can access PHPMyAdmin"
  type        = list(string)
}

variable "tags" {
  description = "Tags to apply to the security group"
  type        = map(string)
  default     = {}
}
