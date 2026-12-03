output "s3_gateway_endpoint_id" {
  description = "ID of the S3 Gateway VPC endpoint."
  value       = aws_vpc_endpoint.s3.id
}

output "s3_gateway_prefix_list_id" {
  description = "S3 managed prefix list ID."
  value       = aws_vpc_endpoint.s3.prefix_list_id
}

output "s3_gateway_route_table_ids" {
  description = "Route tables associated with the S3 Gateway endpoint."
  value       = aws_vpc_endpoint.s3.route_table_ids
}