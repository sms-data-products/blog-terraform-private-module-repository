variable "name" {
  description = "Name prefix applied to all VPC resources."
  type        = string
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC."
  type        = string
}

variable "availability_zones" {
  description = "List of availability zones to deploy subnets into."
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "List of CIDR blocks for private subnets, one per availability zone."
  type        = list(string)
}

variable "public_subnet_cidrs" {
  description = "List of CIDR blocks for public subnets, one per availability zone."
  type        = list(string)
}

variable "single_nat_gateway" {
  description = "If true, provision a single shared NAT Gateway. If false, provision one per AZ."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Map of tags to apply to all resources."
  type        = map(string)
  default     = {}
}
