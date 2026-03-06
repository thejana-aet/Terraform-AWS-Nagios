module "vpc" {
  source = "./modules/vpc"

  project             = var.project
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  availability_zone   = var.availability_zone
  tags                = var.tags
}

module "security_groups" {
  source = "./modules/security-groups"

  project            = var.project
  vpc_id             = module.vpc.vpc_id
  vpc_cidr           = var.vpc_cidr
  ssh_allowed_cidrs  = var.ssh_allowed_cidrs
  http_allowed_cidrs = var.http_allowed_cidrs
  tags               = var.tags
}

module "nagios_server" {
  source = "./modules/ec2"

  project            = var.project
  role               = "nagios-server"
  instance_type      = var.nagios_instance_type
  key_name           = var.key_name
  subnet_id          = module.vpc.public_subnet_id
  security_group_ids = [module.security_groups.nagios_server_sg_id]
  root_volume_size   = var.nagios_root_volume_size
  userdata = templatefile("${path.root}/user-data/nagios-userdata.sh", {
    nagios_admin_password = var.nagios_admin_password
    nagios_version        = var.nagios_version
    plugins_version       = var.plugins_version
  })
  tags = var.tags
}

module "monitored_instance" {
  source = "./modules/ec2"

  project            = var.project
  role               = "jenkins"
  instance_type      = var.monitored_instance_type
  key_name           = var.key_name
  subnet_id          = module.vpc.public_subnet_id
  security_group_ids = [module.security_groups.monitored_instance_sg_id]
  root_volume_size   = var.monitored_root_volume_size
  userdata = templatefile("${path.root}/user-data/ec2-userdata.sh", {
    nagios_server_ip = module.nagios_server.private_ip
  })
  tags = var.tags
}