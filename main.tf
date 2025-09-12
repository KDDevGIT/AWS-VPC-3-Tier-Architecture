locals {
  common_tags ={
    Project = var.project
    Managed = "terraform"
  }
}

# VPC
resource "aws_vpc" "this" {
  cidr_block = var.vpc_cidr
  enable_dns_hostnames = true 
  enable_dns_support = true
  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-vpc"
  }) 
}

# IGW
resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id 
  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-igw"
  })
}

# Public (Web) Subnets 
resource "aws_subnet" "public" {
  for_each = {
    for idx, cidr in var.public_subnet_cidrs : idx => {cidr = cidr, az = var.azs[idx]}
  }
  vpc_id = aws_vpc.this.id 
  cidr_block = each.value.cidr 
  availability_zone = each.value.az 
  map_public_ip_on_launch = true 
  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-public-${each.value.az}"
    Tier = "web"
  })
}

#Private (App) Subnets
resource "aws_subnet" "private" {
    for_each = {
      for idx, cidr in var.app_subnet_cidrs : idx => {cidr = cidr, az = var.azs[idx]}
    }
    vpc_id = aws_vpc.this.id 
    cidr_block = each.value.cidr 
    availability_zone = each.value.az 
    map_customer_owned_ip_on_launch = false 
    tags = merge(local.common_tags, {
        Name = "${var.name_prefix}-app-${each.value.az}"
        Tier = "app"
    })
}

# Private (DB) Subnets
resource "aws_subnet" "db" {
  for_each = {
    for idx, cidr in var.db_subnet_cidrs : idx => {cidr = cidr, az = var.azs[idx]} 
  }
  vpc_id = aws_vpc.this.id 
  cidr_block = each.value.cidr 
  availability_zone = each.value.az 
  map_customer_owned_ip_on_launch = false 
  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-db-${each.value.az}"
    Tier = "db"
  })
}

# Elastic IP to NAT (One -> Many)
resource "aws_eip" "nat" {
  count = var.enable_nat_ha ? length(var.azs) : 1
  domain = "vpc"
  depends_on = [ aws_internet_gateway.this ]
  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-nat-eip-${count.index}"
  })
}

# NAT Gateway
resource "aws_nat_gateway" "this" {
  count = var.enable_nat_ha ? length(var.azs) : 1
  allocation_id = aws_eip.nat[count.index].id 
  subnet_id = values(aws_subnet.public)[var.enable_nat_ha ? tostring(count.index) : "0"].id 
  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-nat-${count.index}"
  })
}

# Public Route Table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id 
  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-nat-${count.index}"
  })
}

# Public Route
resource "aws_route" "public_inet" {
  route_table_id = aws_route_table.public.id 
  destination_cidr_block = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.this.id 
}

# Public Route Association
resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public
  subnet_id = each.value.id 
  route_table_id = aws_route_table.public.id 
}

# App Tier Route Tables to NAT
resource "aws_route_table" "app" {
  for_each = aws_subnet.app 
  vpc_id = aws_vpc.this.id 
  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-rtb-app-${each.value.availability_zone}"
  })
}

# Route for App Tier
# Needs fixing
resource "aws_route" "app_default" {
  for_each = aws_route_table.app
  route_table_id = each.value.id 
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id = var.enable_nat_ha ? aws_nat_gateway.this[tonumber(regex("(.*)([0-9])$", each.value.tags.Name)[2])].id : aws_nat_gateway.this[0].id
}

# Route Table Association for App Tier
resource "aws_route_table_association" "app" {
  for_each = aws_subnet.app 
  subnet_id = each.value.id 
  route_table_id = aws_route_table.app[each.key].id 
}

# DB Tier Route Table
resource "aws_route_table" "db" {
for_each = aws_subnet.db
vpc_id = aws_vpc.this.id
tags = merge(local.common_tags, { Name = "${var.name_prefix}-rtb-db-${each.value.availability_zone}" })
}


resource "aws_route" "db_default" {
for_each = aws_route_table.db
route_table_id = each.value.id
destination_cidr_block = "0.0.0.0/0"
nat_gateway_id = var.enable_nat_ha ? aws_nat_gateway.this[tonumber(regex("(.*)([0-9])$", each.value.tags.Name)[2])].id : aws_nat_gateway.this[0].id
}


resource "aws_route_table_association" "db" {
for_each = aws_subnet.db
subnet_id = each.value.id
route_table_id = aws_route_table.db[each.key].id
}

# Web Security Group
resource "aws_security_group" "web_sg" {
  name = "${var.name_prefix}-web-sg"
  description = "Allow inbound Port 80/443 from Internet"
  vpc_id = aws_vpc.this.id
  ingress {
    from_port = 80
    to_port = 80
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port = 443
    to_port = 443
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-web-sg"
  })
}

# App Security Group
resource "aws_security_group" "app_sg" {
  name = "${var.name_prefix}-app-sg"
  description = "Allow App from Web Tier"
  vpc_id = aws_vpc.this.id 
  ingress {
    description = "App Traffic"
    from_port = 8080
    to_port = 8080
    protocol = "tcp"
    security_groups = [aws_security_group.web_sg.id]
  }
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-app-sg"
  })
}

# Database Security Group
resource "aws_security_group" "db_sg" {
  name = "${var.name_prefix}-db-sg"
  description = "Allow DB From App Tier"
  vpc_id = aws_vpc.this.id 
  ingress {
    description = "PostgreSQL"
    from_port = 5432
    to_port = 5432
    protocol = "tcp"
    security_groups = [aws_security_group.app_sg.id]
  }
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-db-sg"
  })
}
