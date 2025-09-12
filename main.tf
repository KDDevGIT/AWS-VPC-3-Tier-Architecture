locals {
  common_tags ={
    Project = var.project
    Managed = "terraform"
  }
}

resource "aws_vpc" "this" {
  cidr_block = var.vpc_cidr
  enable_dns_hostnames = true 
  enable_dns_support = true
  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-vpc"
  }) 
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id 
  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-igw"
  })
}
