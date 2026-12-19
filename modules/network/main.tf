# Read the availability zones in the current region.
# Subnets use two different zones so one zone failure does not stop the whole network.
data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  # One letter per subnet: index 0 -> a, index 1 -> b.
  zone_letters = ["a", "b"]
}

# The private network for the whole baseline.
resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr

  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name      = "${var.name_prefix}-vpc"
    Project   = var.project
    ManagedBy = "terraform"
  }
}

# Public subnets: traffic from the internet can reach them through the internet gateway.
resource "aws_subnet" "public" {
  count = length(var.public_subnet_cidrs)

  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name      = "${var.name_prefix}-public-${local.zone_letters[count.index]}"
    Project   = var.project
    ManagedBy = "terraform"
  }
}

# Private subnets: no route to the internet. map_public_ip_on_launch stays false.
resource "aws_subnet" "private" {
  count = length(var.private_subnet_cidrs)

  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_subnet_cidrs[count.index]
  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name      = "${var.name_prefix}-private-${local.zone_letters[count.index]}"
    Project   = var.project
    ManagedBy = "terraform"
  }
}

# Internet gateway: the door between the VPC and the internet.
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name      = "${var.name_prefix}-igw"
    Project   = var.project
    ManagedBy = "terraform"
  }
}

# Public route table: sends internet traffic to the internet gateway.
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name      = "${var.name_prefix}-public-rt"
    Project   = var.project
    ManagedBy = "terraform"
  }
}

# Default route: traffic for any address outside the VPC goes to the gateway.
resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

# Attach the public route table to every public subnet.
resource "aws_route_table_association" "public" {
  count = length(var.public_subnet_cidrs)

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# Baseline security group: no inbound traffic, HTTPS outbound only.
resource "aws_security_group" "baseline" {
  name_prefix = "${var.name_prefix}-"
  description = "Baseline security group: no inbound traffic, https outbound only"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name      = "${var.name_prefix}-sg"
    Project   = var.project
    ManagedBy = "terraform"
  }
}

# Outbound: allow HTTPS (TCP 443) to any address.
resource "aws_vpc_security_group_egress_rule" "https" {
  security_group_id = aws_security_group.baseline.id
  description       = "Allow HTTPS outbound"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}