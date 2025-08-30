variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

# variable "igw_id" {
#   type = string
# }

variable "vpc_cidr_block" {
  type = string
}

variable "azs" {
  type = list(string)
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "public" {
  type    = bool
  default = true
}

variable "nat_gateway_id" {
  description = "ID of the NAT Gateway used by private subnets"
  type        = string
}
