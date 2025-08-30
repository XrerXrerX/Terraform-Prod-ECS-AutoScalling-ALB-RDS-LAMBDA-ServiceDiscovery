variable "name" {}

variable "autoscaling_group_arn" {
  description = "Auto Scaling Group ARN for capacity provider"
  type        = string
  default     = null
}

variable "asg_arn" {
  description = "Auto Scaling Group ARN for capacity provider"
  type        = string
  default     = null
}
