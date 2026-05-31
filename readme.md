# AWS VPC Terraform Module

A reusable Terraform module that provisions a production-ready AWS VPC with public and private subnets, internet gateway, NAT gateway, and a security group. The module is tagged and stored in an S3 bucket for versioned reuse across projects.

---

## Architecture

```
                        Internet
                           |
                   [Internet Gateway]
                           |
              ┌────────────────────────┐
              │        VPC             │
              │                        │
              │  ┌──────────────────┐  │
              │  │  Public Subnets  │  │
              │  │  (map public IP) │  │
              │  └────────┬─────────┘  │
              │           │            │
              │    [NAT Gateway]       │
              │           │            │
              │  ┌────────┴─────────┐  │
              │  │  Private Subnets │  │
              │  └──────────────────┘  │
              └────────────────────────┘
```

---

## Resources Created

| Resource | Name | Description |
|---|---|---|
| `aws_vpc` | `bootcamp-vpc` | Main VPC with configurable CIDR |
| `aws_subnet` (public) | `bootcamp-public-subnet-N` | Public subnets, one per AZ |
| `aws_subnet` (private) | `bootcamp-private-subnet-N` | Private subnets, one per AZ |
| `aws_internet_gateway` | `bootcamp-igw` | Internet gateway attached to VPC |
| `aws_eip` | `bootcamp-nat-eip` | Elastic IP for NAT gateway |
| `aws_nat_gateway` | `bootcamp-nat-gateway` | NAT gateway in first public subnet |
| `aws_route_table` (public) | `bootcamp-public-rt` | Route table with IGW route |
| `aws_route_table` (private) | `bootcamp-private-rt` | Route table with NAT gateway route |
| `aws_security_group` | `bootcamp-public-sg` | Security group allowing HTTP/HTTPS inbound |

### Security Group Rules

| Direction | Port | Protocol | Source |
|---|---|---|---|
| Ingress | 443 | TCP | 0.0.0.0/0 |
| Ingress | 80 | TCP | 0.0.0.0/0 |
| Egress | All | All | 0.0.0.0/0 |

---

## Usage

```hcl
module "vpc" {
  source = "s3::https://s3.amazonaws.com/<your-bucket>/vpc-module.zip"

  vpc_cidr             = "10.0.0.0/16"
  public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs = ["10.0.3.0/24", "10.0.4.0/24"]
  azs                  = ["us-east-1a", "us-east-1b"]
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Environment = "production"
    Project     = "bootcamp"
    ManagedBy   = "terraform"
  }
}
```

---

## Input Variables

| Name | Type | Required | Description |
|---|---|---|---|
| `vpc_cidr` | `string` | Yes | CIDR block for the VPC |
| `public_subnet_cidrs` | `list(string)` | Yes | CIDR blocks for public subnets (one per AZ) |
| `private_subnet_cidrs` | `list(string)` | Yes | CIDR blocks for private subnets (one per AZ) |
| `azs` | `list(string)` | Yes | Availability zones for subnet placement |
| `enable_dns_hostnames` | `bool` | Yes | Enable DNS hostnames for the VPC |
| `enable_dns_support` | `bool` | Yes | Enable DNS support for the VPC |
| `tags` | `map(string)` | Yes | Tags applied to all resources via `merge()` |

---

## Outputs

| Name | Type | Description |
|---|---|---|
| `vpc_cidr` | `string` | CIDR block of the created VPC |
| `public_subnet_cidrs` | `list(string)` | CIDR blocks of all public subnets |
| `private_subnet_cidrs` | `list(string)` | CIDR blocks of all private subnets |
| `availability_zones` | `list(string)` | Availability zones in which subnets are deployed |

Reference outputs from a calling module like:

```hcl
module.vpc.vpc_cidr
module.vpc.public_subnet_cidrs
module.vpc.private_subnet_cidrs
module.vpc.availability_zones
```

---

## Tagging

All resources inherit a common set of tags via `merge(var.tags, { Name = "..." })`. Pass environment, team, or cost-centre tags through the `tags` variable and they will be applied to every resource in the module.

---

## S3 Storage

This module is packaged and uploaded to an S3 bucket for version-controlled distribution. To publish a new version:

```bash
# Zip the module
zip -r vpc-module.zip module/vpc/

# Upload to S3
aws s3 cp vpc-module.zip s3://<your-bucket>/vpc-module.zip
```

Reference the module in other projects using the `s3::` source syntax shown in the Usage section above.

---

## Requirements

| Tool | Version |
|---|---|
| Terraform | >= 1.0 |
| AWS Provider | >= 5.0 |
| AWS CLI | >= 2.0 (for S3 upload) |
