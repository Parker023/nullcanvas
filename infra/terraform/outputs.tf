output "app_url" {
  description = "Public URL of the running app (via the ALB)."
  value       = "http://${aws_lb.main.dns_name}"
}

output "rds_endpoint" {
  description = "RDS Postgres endpoint."
  value       = aws_db_instance.main.address
}

output "ecs_cluster" {
  description = "ECS cluster name."
  value       = aws_ecs_cluster.main.name
}
