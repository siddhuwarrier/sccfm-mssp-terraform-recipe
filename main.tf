module "managed_tenants" {
  source                    = "./modules/managed_tenants"
  managed_tenants           = var.managed_tenants
  managed_tenants_to_import = var.managed_tenants_to_import
}

module "msp_portal_users" {
  source           = "./modules/msp_portal_users"
  msp_portal_users = var.msp_portal_users
}