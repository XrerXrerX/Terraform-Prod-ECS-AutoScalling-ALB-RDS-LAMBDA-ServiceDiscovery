
# ─────────────────────────────────────────────────────────────
# NETWORKING: VPC + SUBNET + IGW
# ─────────────────────────────────────────────────────────────
module "vpc" {
  source     = "./modules/vpc"
  name       = var.project_name
  cidr_block = var.vpc_cidr
  tags       = var.tags
}

module "service_discovery" {
  source      = "./modules/service_discovery"
  namespace   = "service.local"
  description = "Internal service discovery for ECS"
  vpc_id      = module.vpc.id
}


module "subnet_public" {
  source         = "./modules/subnet_public"
  name           = "${var.project_name}-subnet"
  vpc_id         = module.vpc.id
  igw_id         = module.vpc.igw_id
  vpc_cidr_block = var.vpc_cidr
  azs            = var.azs
  tags           = var.tags
}

module "subnet_private" {
  source             = "./modules/subnet_private"
  name               = "${var.project_name}-private-subnet"
  vpc_id             = module.vpc.id
  vpc_cidr_block     = var.vpc_cidr
  azs                = var.azs
nat_gateway_id = module.subnet_public.nat_gateway_id
  public             = false
  tags               = var.tags
}

# ─────────────────────────────────────────────────────────────
# RDS MYSQL INSTANCE
# ─────────────────────────────────────────────────────────────

module "rds_mysql" {
  source              = "./modules/rds_mysql"
  project_name        = var.project_name
  environment         = var.environment
  subnet_ids          = module.subnet_private.ids
  security_group_id   = module.sg_rds.sg_id
  instance_class      = "db.t3.micro"
  allocated_storage   = 20
  max_allocated_storage = 100
  db_name             = var.db_name
  db_username         = var.db_user
  db_password         = var.db_password
  multi_az            = false
  backup_retention_period = 7
  deletion_protection = false
  tags                = var.tags
}

# ─────────────────────────────────────────────────────────────
# IAM ECS INSTANCE ROLE
# ─────────────────────────────────────────────────────────────
module "iam_ecs_instance" {
  source       = "./modules/iam_ecs_instance"
  cluster_name = "${var.project_name}-cluster"
}

# ─────────────────────────────────────────────────────────────
# LAUNCH TEMPLATE + AUTO SCALING GROUP
# ─────────────────────────────────────────────────────────────
module "launch_template" {
  source               = "./modules/launch_template"
  cluster_name         = "${var.project_name}-cluster"
  instance_type        = "t3.medium"
  key_name             = var.key_name
  security_group_ids   = [module.sg_ssh.sg_id]
  instance_profile_name = module.iam_ecs_instance.instance_profile_name
  tags                 = var.tags
}

module "autoscaling" {
  source             = "./modules/autoscaling"
  cluster_name       = "${var.project_name}-cluster"
  launch_template_id = module.launch_template.id
  subnet_ids         = module.subnet_private.ids

  min_size           = var.autoscaling_min_size
  max_size           = var.autoscaling_max_size
  desired_capacity   = var.autoscaling_desired_capacity
}

# ─────────────────────────────────────────────────────────────
# ECS CLUSTER
# ─────────────────────────────────────────────────────────────
module "ecs_cluster" {
  source = "./modules/ecs_cluster"
  name   = "${var.project_name}-cluster"
  autoscaling_group_arn = module.autoscaling.arn
}

# ─────────────────────────────────────────────────────────────
# BASTION HOST - SECURE ACCESS TO PRIVATE INSTANCES
# ─────────────────────────────────────────────────────────────
module "bastion_host" {
  source              = "./modules/bastion_host"
  name                = var.project_name
  vpc_id              = module.vpc.id
  subnet_id           = module.subnet_public.ids[0]
  key_name            = var.key_name
  allowed_cidr_blocks = ["your-office-ip/32", "your-office-ip-2/32"]
  tags                = var.tags
}

# ─────────────────────────────────────────────────────────────
# SECURITY GROUPS
# ─────────────────────────────────────────────────────────────
module "sg_ssh" {
  source                    = "./modules/sg_ssh"
  project_name              = "sec-ld-hijau"
  vpc_id                    = module.vpc.id
  bastion_security_group_ids = [module.bastion_host.bastion_security_group_id]
  tags                      = var.tags
}

module "sg_nginx" {
  source       = "./modules/sg_nginx"
  project_name = "sec-ld-hijau"
  vpc_id       = module.vpc.id
  tags         = var.tags
}

module "sg_app" {
  source       = "./modules/sg_app"
  project_name = "sec-ld-hijau"
  vpc_id       = module.vpc.id
  nginx_sg_ids = [module.sg_nginx.sg_id]
  tags         = var.tags
}

module "sg_phpmyadmin" {
  source       = "./modules/sg_phpmyadmin"
  project_name = "sec-ld-hijau"
  vpc_id       = module.vpc.id
  nginx_sg_ids = [module.sg_nginx.sg_id, module.sg_app.sg_id]
  tags         = var.tags
}



# ─────────────────────────────────────────────────────────────
# ALB (LOAD BALANCER UNTUK NGINX)
# ─────────────────────────────────────────────────────────────
module "alb" {
  source              = "./modules/alb"
  name                = var.project_name
  vpc_id              = module.vpc.id
  public_subnet_ids  = module.subnet_public.ids
  security_group_id   = module.sg_nginx.sg_id
  ssl_certificate_arn = var.ssl_certificate_arn
  tags                = var.tags
}

# ─────────────────────────────────────────────────────────────
# ROUTE 53 (DNS MANAGEMENT) - CLOUDFLARE INTEGRATION
# ─────────────────────────────────────────────────────────────
module "route53" {
  count                = var.domain_name != "" ? 1 : 0
  source               = "./modules/route53"
  domain_name          = var.domain_name
  alb_dns_name         = module.alb.alb_dns_name
  alb_zone_id          = module.alb.alb_zone_id
  create_app_subdomain = true
  use_existing_zone    = var.use_cloudflare
  tags                 = var.tags
}

# ───────────────────────────────────────────────────────────── 
# ECS SERVICES
# ─────────────────────────────────────────────────────────────
module "ecs_service_app" {
  source               = "./modules/ecs_service_app"
  image_syair          = var.image_syair
  image_nginx          = var.image_nginx
  cluster_id           = module.ecs_cluster.name
  subnet_ids         = module.subnet_private.ids
  security_group_id    = module.sg_app.sg_id
  execution_role_arn   = module.iam_ecs_instance.ecs_task_execution_role_arn
  task_role_arn        = module.iam_ecs_instance.ecs_task_role_arn
  db_host              = module.rds_mysql.rds_endpoint
  db_name              = var.db_name
  db_user              = var.db_user
  db_password          = var.db_password
  service_registry_arn = module.service_discovery.nginx_registry_arn
  target_group_arn     = module.alb.app_target_group_arn
}



# ─────────────────────────────────────────────────────────────
# PHPMYADMIN UBUNTU INSTANCE
# ─────────────────────────────────────────────────────────────
module "phpmyadmin_instance" {
  source = "./modules/phpmyadmin_instance"

  project_name  = var.project_name
  vpc_id        = module.vpc.id
  subnet_id     = module.subnet_public.ids[0]
  instance_type = "t3.small"
  key_name      = var.key_name
  rds_endpoint  = module.rds_mysql.rds_endpoint
  db_username   = var.db_user
  db_password   = var.db_password
  db_name       = var.db_name
  tags          = var.tags
}

# ─────────────────────────────────────────────────────────────
# RDS SECURITY GROUP
# ─────────────────────────────────────────────────────────────
module "sg_rds" {
  source             = "./modules/sg_rds"
  project_name       = "sec-ld-hijau"
  vpc_id             = module.vpc.id
  app_sg_ids         = [module.sg_app.sg_id]
  phpmyadmin_sg_ids  = [module.bastion_host.bastion_security_group_id, module.phpmyadmin_instance.security_group_id]
  tags               = var.tags
}

# ─────────────────────────────────────────────────────────────
# LIFECYCLE HOOK MONITORING (LAMBDA + CLOUDWATCH EVENTS)
# ─────────────────────────────────────────────────────────────
module "lifecycle_monitor" {
  source           = "./modules/lifecycle_monitor"
  project_name     = var.project_name
  asg_name         = module.autoscaling.name
  cluster_name     = module.ecs_cluster.name
  region           = var.aws_region
  log_group_suffix = var.lifecycle_monitor_log_suffix
  tags             = var.tags
}
