locals {
  region_to_base_url = {
    "US"  = "https://us.manage.security.cisco.com"
    "EU"  = "https://eu.manage.security.cisco.com"
    "APJ" = "https://apj.manage.security.cisco.com"
    "IN"  = "https://in.manage.security.cisco.com"
    "UAE" = "https://uae.manage.security.cisco.com"
  }

  region_to_stack = {
    "US"  = "prod"
    "EU"  = "prodeu"
    "APJ" = "prodapj",
    "IN"  = "prodin",
    "UAE" = "produae"
  }

  tenant_stacks = {
    for i, t in module.managed_tenants.all_tenants :
    t.name => {
      name      = t.name
      region    = t.region
      base_url  = lookup(local.region_to_base_url, t.region, "")
      stack_dir = "${local.region_to_stack[t.region]}/${var.portal_name}/tenants/${t.name}"
    }
  }
}

resource "local_file" "tenant_terragrunt" {
  for_each = local.tenant_stacks

  filename = "${var.repo_root}/${each.value.stack_dir}/terragrunt.hcl"
  content  = <<-EOT
    include "root" {
      path = find_in_parent_folders("root.hcl")
    }

    dependency "msp" {
      config_path = "$${get_repo_root()}/${each.value.region == "US" ? "prod" : each.value.region == "EU" ? "prodeu" : "prodapj"}/${var.portal_name}"
    }

    terraform {
      source = "$${get_repo_root()}/modules/managed_tenant_resources"
    }

    inputs = {
      api_token = dependency.msp.outputs.tenant_api_tokens["${each.key}"]
      base_url  = "${each.value.base_url}"
      firewalls = dependency.msp.outputs.tenant_firewalls["${each.key}"]
    }
  EOT

  file_permission = "0644"
}
