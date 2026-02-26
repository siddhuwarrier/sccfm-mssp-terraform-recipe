resource "sccfm_msp_managed_tenant" "managed_tenants" {
  count = length(var.managed_tenants)

  name         = var.managed_tenants[count.index].name
  display_name = var.managed_tenants[count.index].display_name
}