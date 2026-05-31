output "vpc_cidr" {
    value = aws_vpc.this.cidr_block
}

output "public_subnet_cidrs" {
    value = aws_subnet.public[*].cidr_block
}

output "private_subnet_cidrs" {
    value = aws_subnet.private[*].cidr_block
}

output "availability_zones" {
    value = aws_subnet.public[*].availability_zone
}