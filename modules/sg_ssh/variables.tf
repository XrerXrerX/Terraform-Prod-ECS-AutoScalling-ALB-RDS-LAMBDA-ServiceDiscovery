variable "project_name" {
  description = "Name of the project for naming convention"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where security group will be created"
  type        = string
}

variable "allowed_ssh_cidrs" {
  description = "List of CIDR blocks allowed to SSH"
  type        = list(string)
  default     = ["your-office-ip/32"]
}

variable "bastion_security_group_ids" {
  description = "List of bastion host security group IDs that can SSH to ECS instances"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to the security group"
  type        = map(string)
  default     = {}
}
