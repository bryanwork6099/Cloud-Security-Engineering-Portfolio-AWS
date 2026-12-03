output "vpc_id" {
  description = "VPC ID."
  value       = aws_vpc.this.id
}

output "vpc_cidr" {
  description = "VPC CIDR block."
  value       = aws_vpc.this.cidr_block
}

output "subnet_ids" {
  description = "Subnet IDs keyed by subnet name."
  value = {
    for name, subnet in aws_subnet.this :
    name => subnet.id
  }
}

output "internet_gateway_id" {
  description = "Internet Gateway ID."
  value       = aws_internet_gateway.this.id
}

output "nat_gateway_ids" {
  description = "NAT Gateway IDs keyed by public subnet."
  value = {
    for name, nat in aws_nat_gateway.this :
    name => nat.id
  }
}

output "nat_eip_addresses" {
  description = "Public IP addresses allocated to NAT Gateways."
  value = {
    for name, eip in aws_eip.nat :
    name => eip.public_ip
  }
}

output "route_table_ids" {
  description = "Route table IDs grouped by subnet tier."
  value = {
    public = aws_route_table.public.id
    app = {
      for name, rt in aws_route_table.app : name => rt.id
    }
    data = {
      for name, rt in aws_route_table.data : name => rt.id
    }
  }
}