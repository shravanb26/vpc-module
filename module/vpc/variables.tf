variable "vpc_cidr" {
  description = "CIDR block for vpc"
  type = string
}

variable "public_subnet_cidrs"{
    description = "public subnet cidr blocks"
    type = list(string) 
}

variable "private_subnet_cidrs"{
    description = "private subnet cidr blocks"
    type = list(string)
}

variable "azs"{
    description = "Availability zones for subnets"
    type = list(string)
}

variable "enable_dns_hostnames" {
    description = "enable/disable dns hostnames for vpc"
    type = bool
}

variable "enable_dns_support" {
    description = "enable/disable dns support for vpc"
    type = bool
}

variable "tags" {
    description = "A map of tags to assisgn to the resource"
    type = map(string)
}
