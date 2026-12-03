output "alb_arn" {
  description = "Application Load Balancer ARN."
  value       = aws_lb.application.arn
}

output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer."
  value       = aws_lb.application.dns_name
}

output "alb_zone_id" {
  description = "Route 53 hosted zone ID of the ALB."
  value       = aws_lb.application.zone_id
}

output "target_group_arn" {
  description = "Application target group ARN."
  value       = aws_lb_target_group.application.arn
}

output "listener_arn" {
  description = "HTTP listener ARN."
  value       = aws_lb_listener.http.arn
}
