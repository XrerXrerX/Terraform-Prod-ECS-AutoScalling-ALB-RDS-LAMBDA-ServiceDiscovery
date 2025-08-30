variable "project_name" {
  description = "Name of the project for naming convention"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where security group will be created"
  type        = string
}

variable "app_sg_ids" {
  description = "List of app security group IDs that can access RDS"
  type        = list(string)
}

variable "phpmyadmin_sg_ids" {
  description = "List of phpmyadmin security group IDs that can access RDS"
  type        = list(string)
}

variable "tags" {
  description = "Tags to apply to the security group"
  type        = map(string)
  default     = {}
}
