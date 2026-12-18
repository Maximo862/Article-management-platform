output "target_group_arn" {
  value = aws_lb_target_group.backend.arn
}

output "listener_arn" {
  value = aws_lb_listener.http.arn
}

output "security_group_id" {
  value = aws_security_group.alb.id
}