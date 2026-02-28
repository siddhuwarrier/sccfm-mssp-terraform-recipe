resource "sccfm_cdfmc" "cdfmc" {
}

locals {
  asas = { for asa in var.firewalls.asas : asa.name => asa }
  ftds = { for ftd in var.firewalls.ftds : ftd.name => ftd }
}

resource "sccfm_asa_device" "asas" {
  for_each = local.asas

  name               = each.value.name
  connector_type     = each.value.connector_type
  socket_address     = each.value.socket_address
  username           = each.value.username
  password           = each.value.password
  ignore_certificate = each.value.ignore_certificate
  connector_name     = each.value.connector_type == "CDG" ? null : each.value.connector_name
  labels             = each.value.labels
  grouped_labels     = each.value.grouped_labels
}

# --- FTD onboarding ---
data "fmc_access_control_policy" "default" {
  name = "Default Access Control Policy"
}

resource "sccfm_ftd_device" "ftds" {
  for_each = local.ftds

  name               = each.value.name
  access_policy_name = data.fmc_access_control_policy.default.name
  licenses           = each.value.licenses
  virtual            = each.value.virtual
  performance_tier   = each.value.virtual ? each.value.performance_tier : null
  labels             = each.value.labels
  grouped_labels     = each.value.grouped_labels
}

resource "terraform_data" "ftd_register" {
  for_each = local.ftds

  triggers_replace = [sccfm_ftd_device.ftds[each.key].generated_command]

  provisioner "local-exec" {
    interpreter = ["bash", "-c"]
    command     = <<-EOT
      set -euo pipefail
      SSH_OPTS="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR"
      if [ -n "$BASTION_HOST" ]; then
        echo "Connecting to FTD $FTD_IP via bastion $BASTION_HOST:$BASTION_PORT..."
        sshpass -p "$BASTION_PASSWORD" \
          ssh $SSH_OPTS -p "$BASTION_PORT" "$BASTION_USERNAME@$BASTION_HOST" \
          "sshpass -p '$FTD_PASSWORD' ssh $SSH_OPTS admin@$FTD_IP '$FTD_COMMAND'"
      else
        echo "Connecting directly to FTD $FTD_IP..."
        sshpass -p "$FTD_PASSWORD" \
          ssh $SSH_OPTS "admin@$FTD_IP" "$FTD_COMMAND"
      fi
      echo "Registration command sent successfully."
    EOT

    environment = {
      FTD_IP           = each.value.ip_address
      FTD_PASSWORD     = each.value.password
      FTD_COMMAND      = sccfm_ftd_device.ftds[each.key].generated_command
      BASTION_HOST     = each.value.bastion_host != null ? each.value.bastion_host : ""
      BASTION_PORT     = tostring(each.value.bastion_port)
      BASTION_USERNAME = each.value.bastion_username != null ? each.value.bastion_username : ""
      BASTION_PASSWORD = each.value.bastion_password != null ? each.value.bastion_password : ""
    }
  }
}

resource "sccfm_ftd_device_onboarding" "ftds" {
  for_each = local.ftds

  ftd_uid = sccfm_ftd_device.ftds[each.key].id

  depends_on = [terraform_data.ftd_register]
}
