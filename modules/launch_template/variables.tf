variable "cluster_name" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "key_name" {
  type = string
}

variable "security_group_ids" {
  type = list(string)
  description = "List of security group IDs for EC2 instances"
}

variable "instance_profile_name" {
  type = string
  description = "Name of the IAM instance profile for ECS instances"
}

variable "tags" {
  type = map(string)
}

