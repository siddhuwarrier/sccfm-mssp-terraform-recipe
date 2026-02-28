include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependency "msp" {
  config_path = "${get_repo_root()}/prodapj/scc_msp_demo_manager"
}

terraform {
  source = "${get_repo_root()}/modules/managed_tenant_resources"
}

inputs = {
  api_token = dependency.msp.outputs.tenant_api_tokens["CDO_ah-beng-cybersec-pte-ltd__tb2upr"]
  base_url  = "https://api.apj.security.cisco.com/firewall"
}
