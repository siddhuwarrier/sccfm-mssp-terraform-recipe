

output "tenant_configs" {
  # Structure: list(object({ name = string, uid = string, region = string, api_token = string }))
  description = "Per-tenant configuration for generating downstream stacks"
  sensitive   = true
  value = [
    for i, t in module.managed_tenants.tenant_configs : {
      name      = t.name
      uid       = t.uid
      region    = t.region
      api_token = t.api_token
    }
  ]
}

output "tenant_api_tokens" {
  description = "Map of tenant name to API token for downstream stacks"
  sensitive   = true
  value       = module.managed_tenants.tenant_api_tokens
}

output "tenant_firewalls" {
  description = "Map of tenant name to firewalls config for downstream stacks"
  sensitive   = true
  value       = module.managed_tenants.tenant_firewalls
}
