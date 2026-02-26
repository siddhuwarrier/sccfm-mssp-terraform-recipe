module "managed_tenants" {
  source          = "./modules/managed_tenants"
  managed_tenants = var.managed_tenants
}
