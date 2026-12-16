# Read the availability zones in the current region.
# Subnets use two different zones so one zone failure does not stop the whole network.
data "aws_availability_zones" "available" {
  state = "available"
}

# The private network for the whole baseline.
# /16 gives 65,536 addresses, enough to split into /24 subnets.
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  # DNS must work inside the VPC, and resources need automatic DNS names.
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name      = "secure-baseline-vpc"
    Project   = "terraform-aws-secure-baseline"
    ManagedBy = "terraform"
  }
}

# Public subnets: traffic from the internet can reach them through the internet gateway.
resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name      = "secure-baseline-public-a"
    Project   = "terraform-aws-secure-baseline"
    ManagedBy = "terraform"
  }
}

resource "aws_subnet" "public_b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = true

  tags = {
    Name      = "secure-baseline-public-b"
    Project   = "terraform-aws-secure-baseline"
    ManagedBy = "terraform"
  }
}

# Private subnets: no route to the internet. map_public_ip_on_launch stays false.
resource "aws_subnet" "private_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.11.0/24"
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Name      = "secure-baseline-private-a"
    Project   = "terraform-aws-secure-baseline"
    ManagedBy = "terraform"
  }
}

resource "aws_subnet" "private_b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.12.0/24"
  availability_zone = data.aws_availability_zones.available.names[1]

  tags = {
    Name      = "secure-baseline-private-b"
    Project   = "terraform-aws-secure-baseline"
    ManagedBy = "terraform"
  }
}

# Internet gateway: the door between the VPC and the internet.
# It does nothing until a route table sends traffic to it.
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name      = "secure-baseline-igw"
    Project   = "terraform-aws-secure-baseline"
    ManagedBy = "terraform"
  }
}

# Public route table: sends internet traffic to the internet gateway.
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name      = "secure-baseline-public-rt"
    Project   = "terraform-aws-secure-baseline"
    ManagedBy = "terraform"
  }
}

# Default route: traffic for any address outside the VPC goes to the gateway.
resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

# Attach the public route table to the two public subnets.
resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_b" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public.id
}

# Baseline security group: no inbound traffic, HTTPS outbound only.
resource "aws_security_group" "baseline" {
  name_prefix = "secure-baseline-"
  description = "Baseline security group: no inbound traffic, https outbound only"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name      = "secure-baseline-sg"
    Project   = "terraform-aws-secure-baseline"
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