module "vpc" {
  source = "../../modules/vpc"

  project_name = var.project_name
  environment  = var.environment
  vpc_cidr     = var.vpc_cidr
  subnets      = var.subnets
  common_tags  = var.common_tags
}

module "security" {
  source = "../../modules/security"

  vpc_id       = module.vpc.vpc_id
  project_name = var.project_name
  environment  = var.environment
  common_tags  = var.common_tags
}

module "flow_logs" {
  source = "../../modules/flow-logs"

  vpc_id       = module.vpc.vpc_id
  project_name = var.project_name
  environment  = var.environment

  cloudwatch_retention_days = 14
  s3_retention_days         = 90

  common_tags = var.common_tags
}
module "endpoints" {
  source = "../../modules/endpoints"

  vpc_id = module.vpc.vpc_id

  route_table_ids = [
    module.vpc.route_table_ids.app["app-a"],
    module.vpc.route_table_ids.app["app-b"],
    module.vpc.route_table_ids.data["data-a"],
    module.vpc.route_table_ids.data["data-b"]
  ]

  project_name = var.project_name
  environment  = var.environment
  common_tags  = var.common_tags
}

module "compute" {
  source = "../../modules/compute"

  project_name = var.project_name
  environment  = var.environment

  instances = {
    app-a = module.vpc.subnet_ids["app-a"]
    app-b = module.vpc.subnet_ids["app-b"]
  }

  app_security_group_id = module.security.app_security_group_id

  instance_type    = "t3.micro"
  root_volume_size = 8

  common_tags = var.common_tags
}
module "database" {
  source = "../../modules/database"

  project_name = var.project_name
  environment  = var.environment

  subnet_ids = [
    module.vpc.subnet_ids["data-a"],
    module.vpc.subnet_ids["data-b"]
  ]

  database_security_group_id = module.security.database_security_group_id

  instance_class  = "db.t3.micro"
  database_name   = "portfolioapp"
  master_username = "portfolio_admin"

  common_tags = var.common_tags
}
module "load_balancer" {
  source = "../../modules/load-balancer"

  project_name = var.project_name
  environment  = var.environment

  vpc_id = module.vpc.vpc_id

  public_subnet_ids = [
    module.vpc.subnet_ids["public-a"],
    module.vpc.subnet_ids["public-b"]
  ]

  alb_security_group_id = module.security.alb_security_group_id
  target_instance_ids   = module.compute.instance_ids

  common_tags = var.common_tags
}
