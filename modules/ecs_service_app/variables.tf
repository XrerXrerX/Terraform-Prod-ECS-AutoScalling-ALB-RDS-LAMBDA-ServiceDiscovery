variable "image_syair" {
  description = "Docker image for the app"
  type        = string
}

variable "image_nginx" {
  description = "Docker image for Nginx"
  type        = string
}

variable "cluster_id" {
  description = "ECS cluster ID"
  type        = string
}

variable "subnet_ids" {
  description = "List of private subnet IDs"
  type        = list(string)
}

variable "security_group_id" {
  description = "Security group for the app container"
  type        = string
}

variable "execution_role_arn" {
  description = "ECS task execution role ARN"
  type        = string
}

variable "task_role_arn" {
  description = "ECS task role ARN"
  type        = string
}

variable "db_host" {
  description = "Hostname for MySQL database"
  type        = string
}

variable "db_name" {
  type = string
}

variable "db_user" {
  type = string
}

variable "db_password" {
  type = string
}


variable "service_registry_arn" {
  type = string
}

variable "target_group_arn" {
  description = "Target group ARN for load balancer"
  type        = string
}
