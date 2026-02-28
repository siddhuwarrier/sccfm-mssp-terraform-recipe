include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

locals {
  secrets = jsondecode(sops_decrypt_file("${get_terragrunt_dir()}/secrets.sops.json"))
}

terraform {
  source = "${get_repo_root()}"
}

inputs = {
  portal_name              = include.root.locals.portal_name
  api_token                = local.secrets.api_token
  repo_root                = get_repo_root()
  managed_tenants          = try(local.secrets.managed_tenants, [])
  managed_tenants_to_import = try(local.secrets.managed_tenants_to_import, [])
}
