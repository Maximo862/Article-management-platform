output "cluster_id" {
  value = aws_ecs_cluster.main.id
}

output "ecr_repository_url" {
  value = aws_ecr_repository.backend.repository_url
}

output "ecr_repository_arn" {
  value = aws_ecr_repository.backend.arn
}

output "ecs_service_arn" {
  value = aws_ecs_service.backend.arn
}

output "ecs_task_definition_arn" {
  value = aws_ecs_task_definition.backend.arn
}

output "execution_role_arn" {
  value = aws_iam_role.ecs_execution.arn
}

output "cluster_name" {
  value = aws_ecs_cluster.main.name
}

output "service_name" {
  value = aws_ecs_service.backend.name
}