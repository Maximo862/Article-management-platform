module "network" {
  source = "./modules/network"

  vpc_cidr        = var.vpc_cidr
  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets
}

module "alb" {
  source = "./modules/alb"

  vpc_id            = module.network.vpc_id
  public_subnet_ids = module.network.public_subnet_ids
  certificate_arn   = aws_acm_certificate_validation.backend.certificate_arn
}

module "ecs" {
  source = "./modules/ecs"

  vpc_id                = module.network.vpc_id
  alb_security_group_id = module.alb.security_group_id
  target_group_arn      = module.alb.target_group_arn
  private_subnet_ids    = module.network.private_subnet_ids
  desired_count         = var.desired_count

  mongodb_secret_arn = data.aws_secretsmanager_secret.mongodb.arn
  auth_secret_arn    = data.aws_secretsmanager_secret.auth.arn

  mongodb_db_name = var.mongodb_db_name
  backend_url     = var.backend_url
  client_origin   = var.client_origin

  depends_on = [module.alb]
}

module "monitoring" {
  source = "./modules/monitoring"

  cluster_name            = module.ecs.cluster_name
  service_name            = module.ecs.service_name
  alert_email             = var.alert_email
  alb_arn_suffix          = module.alb.alb_arn_suffix
  target_group_arn_suffix = module.alb.target_group_arn_suffix
}