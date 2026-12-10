output "vpc_id" {
  description = "ID of the environment VPC."
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs for the ALB and NAT gateways."
  value       = [for az_id in local.az_ids : aws_subnet.public[az_id].id]
}

output "app_subnet_ids" {
  description = "Private application subnet IDs."
  value       = [for az_id in local.az_ids : aws_subnet.app[az_id].id]
}

output "database_subnet_ids" {
  description = "Private database subnet IDs."
  value       = [for az_id in local.az_ids : aws_subnet.database[az_id].id]
}

output "app_subnet_cidrs" {
  description = "Private application subnet CIDRs."
  value       = values(local.app_subnets)
}

output "database_subnet_cidrs" {
  description = "Private database subnet CIDRs."
  value       = values(local.database_subnets)
}
