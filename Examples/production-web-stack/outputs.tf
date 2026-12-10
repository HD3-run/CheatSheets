output "application_url" {
  description = "HTTPS URL of the application."
  value       = "https://${var.domain_name}"
}

output "load_balancer_dns_name" {
  description = "AWS-generated DNS name of the public ALB."
  value       = aws_lb.app.dns_name
}

output "database_endpoint" {
  description = "Private RDS endpoint; it is reachable only from authorized VPC workloads."
  value       = aws_db_instance.app.address
}

output "database_port" {
  description = "PostgreSQL port."
  value       = aws_db_instance.app.port
}

output "vpc_id" {
  description = "ID of the environment VPC."
  value       = module.network.vpc_id
}
