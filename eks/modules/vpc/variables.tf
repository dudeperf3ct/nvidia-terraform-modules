variable "vpc_name" {
  type        = string
  default     = "eks-vpc"
  description = "Name for VPC"
}

variable "cidr_block" {
  type        = string
  default     = "10.0.0.0/16"
  description = "CIDR for VPC"
}

variable "private_subnets" {
  type        = list(any)
  description = "List of subnet ranges for the Private VPC"
  default     = ["10.0.0.0/19", "10.0.32.0/19", "10.0.64.0/19"]
}

variable "public_subnets" {
  type        = list(any)
  description = "List of subnet ranges for the Private VPC"
  default     = ["10.0.96.0/19", "10.0.128.0/19", "10.0.160.0/19"]
}

variable "enable_nat_gateway" {
  description = "Should be true if you want to provision NAT Gateways for each of your private networks"
  default     = true
  type        = bool
}

variable "single_nat_gateway" {
  type        = bool
  description = "Should be true if you want to provision a single shared NAT Gateway across all of your private networks"
  default     = false
}

variable "enable_dns_support" {
  type        = bool
  default     = true
  description = "Whether or not the Default VPC has DNS support"
}

variable "enable_dns_hostnames" {
  description = "Whether or not the Default VPC has DNS hostname support"
  default     = true
  type        = bool
}
