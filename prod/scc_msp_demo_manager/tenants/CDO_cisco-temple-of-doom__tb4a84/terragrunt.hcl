include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependency "msp" {
  config_path = "${get_repo_root()}/prod/scc_msp_demo_manager"
}

terraform {
  source = "${get_repo_root()}/modules/managed_tenant_resources"
}

inputs = {
  api_token = dependency.msp.outputs.tenant_api_tokens["CDO_cisco-temple-of-doom__tb4a84"]
  base_url  = "https://us.manage.security.cisco.com"
  firewalls = dependency.msp.outputs.tenant_firewalls["CDO_cisco-temple-of-doom__tb4a84"]
}
