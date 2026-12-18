data "aws_secretsmanager_secret" "mongodb" {
  name = "article-management/mongodb-uri"
}

data "aws_secretsmanager_secret" "auth" {
  name = "article-management/better-auth-secret"
}