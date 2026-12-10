module "network" {
  source = "./modules/network"

  name_prefix           = local.name_prefix
  vpc_cidr              = var.vpc_cidr
  availability_zone_ids = var.availability_zone_ids
  tags                  = local.common_tags
}
