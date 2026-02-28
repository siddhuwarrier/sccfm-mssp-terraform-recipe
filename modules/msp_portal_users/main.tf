resource "sccfm_user" "msp_portal_users" {
  count = length(var.msp_portal_users)

  name             = var.msp_portal_users[count.index].name
  role             = var.msp_portal_users[count.index].role
  first_name       = var.msp_portal_users[count.index].first_name
  last_name        = var.msp_portal_users[count.index].last_name
  is_api_only_user = false
}
