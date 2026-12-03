resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-vpc"
  })
}

resource "aws_subnet" "this" {
  for_each = var.subnets

  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value.cidr_block
  availability_zone       = each.value.availability_zone
  map_public_ip_on_launch = each.value.tier == "public"

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-${each.key}"
    Tier = each.value.tier
  })
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-igw"
  })
}

resource "aws_eip" "nat" {
  for_each = {
    for name, subnet in var.subnets :
    name => subnet if subnet.tier == "public"
  }

  domain = "vpc"

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-${each.key}-nat-eip"
  })
}

resource "aws_nat_gateway" "this" {
  for_each = aws_eip.nat

  allocation_id = each.value.id
  subnet_id     = aws_subnet.this[each.key].id

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-${each.key}-nat"
  })

  depends_on = [
    aws_internet_gateway.this
  ]
}
# Public route table shared by both public subnets
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-public-rt"
    Tier = "public"
  })
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}

resource "aws_route_table_association" "public" {
  for_each = {
    for name, subnet in var.subnets :
    name => subnet if subnet.tier == "public"
  }

  subnet_id      = aws_subnet.this[each.key].id
  route_table_id = aws_route_table.public.id
}

# Separate private application route tables for AZ-level NAT resilience
resource "aws_route_table" "app" {
  for_each = {
    for name, subnet in var.subnets :
    name => subnet if subnet.tier == "app"
  }

  vpc_id = aws_vpc.this.id

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-${each.key}-rt"
    Tier = "app"
  })
}

resource "aws_route" "app_nat" {
  for_each = aws_route_table.app

  route_table_id         = each.value.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this[replace(each.key, "app", "public")].id
}

resource "aws_route_table_association" "app" {
  for_each = {
    for name, subnet in var.subnets :
    name => subnet if subnet.tier == "app"
  }

  subnet_id      = aws_subnet.this[each.key].id
  route_table_id = aws_route_table.app[each.key].id
}

# Isolated data route tables: local VPC route only, no internet default route
resource "aws_route_table" "data" {
  for_each = {
    for name, subnet in var.subnets :
    name => subnet if subnet.tier == "data"
  }

  vpc_id = aws_vpc.this.id

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-${each.key}-rt"
    Tier = "data"
  })
}

resource "aws_route_table_association" "data" {
  for_each = {
    for name, subnet in var.subnets :
    name => subnet if subnet.tier == "data"
  }

  subnet_id      = aws_subnet.this[each.key].id
  route_table_id = aws_route_table.data[each.key].id
}

# ------------------------------------------------------------
# Network ACLs: separate public, application, and data tiers
# ------------------------------------------------------------

locals {
  public_subnets = {
    for name, subnet in var.subnets :
    name => subnet if subnet.tier == "public"
  }

  app_subnets = {
    for name, subnet in var.subnets :
    name => subnet if subnet.tier == "app"
  }

  data_subnets = {
    for name, subnet in var.subnets :
    name => subnet if subnet.tier == "data"
  }
}

resource "aws_network_acl" "public" {
  vpc_id = aws_vpc.this.id

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-public-nacl"
    Tier = "public"
  })
}

resource "aws_network_acl" "app" {
  vpc_id = aws_vpc.this.id

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-app-nacl"
    Tier = "app"
  })
}

resource "aws_network_acl" "data" {
  vpc_id = aws_vpc.this.id

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-data-nacl"
    Tier = "data"
  })
}

# PUBLIC NACL INBOUND
# HTTP from internet to the public ALB.
resource "aws_network_acl_rule" "public_ingress_http" {
  network_acl_id = aws_network_acl.public.id
  rule_number    = 100
  egress         = false
  protocol       = "6"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 80
  to_port        = 80
}

# HTTPS traffic from application subnets to their NAT Gateways.
resource "aws_network_acl_rule" "public_ingress_nat_https" {
  for_each = local.app_subnets

  network_acl_id = aws_network_acl.public.id
  rule_number    = 110 + index(sort(keys(local.app_subnets)), each.key) * 10
  egress         = false
  protocol       = "6"
  rule_action    = "allow"
  cidr_block     = each.value.cidr_block
  from_port      = 443
  to_port        = 443
}

# Return traffic from internet to NAT Gateway ephemeral ports.
resource "aws_network_acl_rule" "public_ingress_ephemeral" {
  network_acl_id = aws_network_acl.public.id
  rule_number    = 200
  egress         = false
  protocol       = "6"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 1024
  to_port        = 65535
}

# PUBLIC NACL OUTBOUND
# ALB traffic to application servers.
resource "aws_network_acl_rule" "public_egress_app" {
  for_each = local.app_subnets

  network_acl_id = aws_network_acl.public.id
  rule_number    = 100 + index(sort(keys(local.app_subnets)), each.key) * 10
  egress         = true
  protocol       = "6"
  rule_action    = "allow"
  cidr_block     = each.value.cidr_block
  from_port      = 8080
  to_port        = 8080
}

# HTTPS traffic from NAT Gateways to internet destinations.
resource "aws_network_acl_rule" "public_egress_https" {
  network_acl_id = aws_network_acl.public.id
  rule_number    = 200
  egress         = true
  protocol       = "6"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 443
  to_port        = 443
}

# Return traffic to internet clients and application subnets.
resource "aws_network_acl_rule" "public_egress_ephemeral" {
  network_acl_id = aws_network_acl.public.id
  rule_number    = 210
  egress         = true
  protocol       = "6"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 1024
  to_port        = 65535
}

# APPLICATION NACL INBOUND
# ALB traffic to application servers.
resource "aws_network_acl_rule" "app_ingress_alb" {
  for_each = local.public_subnets

  network_acl_id = aws_network_acl.app.id
  rule_number    = 100 + index(sort(keys(local.public_subnets)), each.key) * 10
  egress         = false
  protocol       = "6"
  rule_action    = "allow"
  cidr_block     = each.value.cidr_block
  from_port      = 8080
  to_port        = 8080
}

# Return traffic for NAT, ALB, and database connections.
# Security groups continue to enforce workload-level access.
resource "aws_network_acl_rule" "app_ingress_ephemeral" {
  network_acl_id = aws_network_acl.app.id
  rule_number    = 200
  egress         = false
  protocol       = "6"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 1024
  to_port        = 65535
}

# APPLICATION NACL OUTBOUND
# PostgreSQL traffic to isolated data subnets.
resource "aws_network_acl_rule" "app_egress_database" {
  for_each = local.data_subnets

  network_acl_id = aws_network_acl.app.id
  rule_number    = 100 + index(sort(keys(local.data_subnets)), each.key) * 10
  egress         = true
  protocol       = "6"
  rule_action    = "allow"
  cidr_block     = each.value.cidr_block
  from_port      = 5432
  to_port        = 5432
}

# HTTPS for SSM and software updates through NAT.
resource "aws_network_acl_rule" "app_egress_https" {
  network_acl_id = aws_network_acl.app.id
  rule_number    = 200
  egress         = true
  protocol       = "6"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 443
  to_port        = 443
}

# ALB response traffic to public subnet ephemeral ports.
resource "aws_network_acl_rule" "app_egress_ephemeral" {
  for_each = local.public_subnets

  network_acl_id = aws_network_acl.app.id
  rule_number    = 300 + index(sort(keys(local.public_subnets)), each.key) * 10
  egress         = true
  protocol       = "6"
  rule_action    = "allow"
  cidr_block     = each.value.cidr_block
  from_port      = 1024
  to_port        = 65535
}

# DATA NACL INBOUND
# PostgreSQL access from application subnets only.
resource "aws_network_acl_rule" "data_ingress_postgresql" {
  for_each = local.app_subnets

  network_acl_id = aws_network_acl.data.id
  rule_number    = 100 + index(sort(keys(local.app_subnets)), each.key) * 10
  egress         = false
  protocol       = "6"
  rule_action    = "allow"
  cidr_block     = each.value.cidr_block
  from_port      = 5432
  to_port        = 5432
}

# DATA NACL OUTBOUND
# Database response traffic to application ephemeral ports.
resource "aws_network_acl_rule" "data_egress_ephemeral" {
  for_each = local.app_subnets

  network_acl_id = aws_network_acl.data.id
  rule_number    = 100 + index(sort(keys(local.app_subnets)), each.key) * 10
  egress         = true
  protocol       = "6"
  rule_action    = "allow"
  cidr_block     = each.value.cidr_block
  from_port      = 1024
  to_port        = 65535
}

# Associate each subnet with its tier-specific NACL.
resource "aws_network_acl_association" "public" {
  for_each = local.public_subnets

  network_acl_id = aws_network_acl.public.id
  subnet_id      = aws_subnet.this[each.key].id
}

resource "aws_network_acl_association" "app" {
  for_each = local.app_subnets

  network_acl_id = aws_network_acl.app.id
  subnet_id      = aws_subnet.this[each.key].id
}

resource "aws_network_acl_association" "data" {
  for_each = local.data_subnets

  network_acl_id = aws_network_acl.data.id
  subnet_id      = aws_subnet.this[each.key].id
}