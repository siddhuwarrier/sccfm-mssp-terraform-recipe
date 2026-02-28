# Root terragrunt.hcl - common configuration for all MSP portals

locals {
  # Parse the path to extract environment and portal name
  path_components = split("/", path_relative_to_include())
  environment     = local.path_components[0]
  portal_name     = length(local.path_components) > 1 ? local.path_components[1] : ""
}

# Configure remote state - using local backend by default, switch to S3/GCS as needed
remote_state {
  backend = "local"
  config = {
    path = "${get_parent_terragrunt_dir()}/.terragrunt-cache/${path_relative_to_include()}/terraform.tfstate"
  }
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
}
