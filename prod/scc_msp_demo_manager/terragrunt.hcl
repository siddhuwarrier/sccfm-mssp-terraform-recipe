include "root" {
  path = find_in_parent_folders()
}

locals {
  secrets = jsondecode(sops_decrypt_file("${get_terragrunt_dir()}/secrets.sops.json"))
}

terraform {
  source = "${get_repo_root()}"
}

inputs = {
  api_token = local.secrets.api_token
}
