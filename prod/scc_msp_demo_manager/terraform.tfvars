base_url = "https://api.us.security.cisco.com/firewall"

managed_tenants = [
  {
    name         = "bigly-cyber-solutions-llc"
    display_name = "Bigly Cyber Solutions LLC"
  },
  {
    name         = "tremendous-firewalls-inc"
    display_name = "Tremendous Firewalls Inc"
  },
  {
    name         = "maga-managed-security-corp"
    display_name = "MAGA Managed Security Corp"
  },
  {
    name         = "covfefe-cloud-defense-llc"
    display_name = "Covfefe Cloud Defense LLC"
  },
  {
    name         = "winning-networks-inc"
    display_name = "Winning Networks Inc"
  },
]

msp_portal_users = [
  {
    name = "adabragg@cisco.com"
    first_name = "Adam"
    last_name = "Bragg"
    role = "ROLE_SUPER_ADMIN"
  },
  {
    name = "aahackne@cisco.com"
    first_name = "Aaron"
    last_name = "Hackney"
    role = "ROLE_SUPER_ADMIN"
  }
]