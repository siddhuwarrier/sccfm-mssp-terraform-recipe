locals {
  automation_user      = "automation-user"
  automation_user_role = "ROLE_SUPER_ADMIN"

  all_tenants = concat(
    [for i, t in sccfm_msp_managed_tenant.managed_tenants : {
      uid       = t.id
      name      = t.name
      region    = t.region
      firewalls = var.managed_tenants[i].firewalls
    }],
    [for i, t in data.sccfm_msp_managed_tenant.managed_tenants : {
      uid       = t.id
      name      = t.name
      region    = t.region
      firewalls = var.managed_tenants_to_import[i].firewalls
    }],
  )
}
resource "sccfm_msp_managed_tenant" "managed_tenants" {
  count = length(var.managed_tenants)

  name         = var.managed_tenants[count.index].name
  display_name = var.managed_tenants[count.index].display_name
}

data "sccfm_msp_managed_tenant" "managed_tenants" {
  count = length(var.managed_tenants_to_import)
  name  = var.managed_tenants_to_import[count.index].name
}

# create an automation user per tenant (provisioned + imported)
resource "sccfm_msp_managed_tenant_users" "automation_users" {
  count      = length(local.all_tenants)
  tenant_uid = local.all_tenants[count.index].uid
  users = [
    {
      username      = local.automation_user
      roles         = [local.automation_user_role]
      api_only_user = true
    }
  ]
}

resource "sccfm_msp_managed_tenant_user_api_token" "automation_user_tokens" {
  count      = length(local.all_tenants)
  tenant_uid = local.all_tenants[count.index].uid
  user_uid   = sccfm_msp_managed_tenant_users.automation_users[count.index].users[0].id
}