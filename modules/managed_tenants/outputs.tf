output "all_tenants" {
  # Structure: list(object({ name = string, uid = string, region = string }))
  description = "Non-sensitive tenant metadata for stack generation"
  value       = local.all_tenants
}

output "tenant_configs" {
  # Structure: list(object({ name = string, uid = string, region = string, api_token = string }))
  description = "Per-tenant configuration for generating downstream stacks"
  sensitive   = true
  value = [
    for i, t in local.all_tenants : {
      name      = t.name
      uid       = t.uid
      region    = t.region
      api_token = sccfm_msp_managed_tenant_user_api_token.automation_user_tokens[i].api_token
    }
  ]
}

output "tenant_api_tokens" {
  description = "Map of tenant name to API token for downstream stacks"
  sensitive   = true
  value = {
    for i, t in local.all_tenants :
    t.name => sccfm_msp_managed_tenant_user_api_token.automation_user_tokens[i].api_token
  }
}

output "tenant_firewalls" {
  description = "Map of tenant name to firewalls config for downstream stacks"
  sensitive   = true
  value = {
    for t in local.all_tenants :
    t.name => t.firewalls
  }
}
