# Recipe for automating your MSSP lifecycle using SCC Firewall Manager

Automated provisioning and management of tenants across multiple SCC Firewall Manager MSP portals using [Terragrunt](https://terragrunt.gruntwork.io/) and the [CiscoDevNet/sccfm](https://registry.terraform.io/providers/CiscoDevNet/sccfm/latest) Terraform provider.

## Project Structure

```
terragrunt.hcl                      # skip = true, enables `terragrunt run-all` discovery
root.hcl                            # Shared Terragrunt config (backend, locals)
.sops.yaml                          # SOPS encryption rules (AGE public key)
providers.tf                        # Provider version pins
main.tf                             # Root module wiring
variables.tf                        # Root variable declarations
outputs.tf                          # Outputs consumed by tenant stacks
tenant_stacks.tf                    # Auto-generates per-tenant Terragrunt stacks

modules/
├── managed_tenants/                # Create/import tenants, automation users, API tokens
├── managed_tenant_resources/       # Per-tenant resources (cdFMC, ASA devices, FTD devices)
└── msp_portal_users/               # MSP portal user management

<region>/<portal_name>/             # One directory per MSP portal
├── terragrunt.hcl                  # Includes root.hcl, decrypts SOPS, wires inputs
├── terraform.tfvars                # Non-sensitive config (base_url, msp_portal_users)
├── secrets.sops.json               # Encrypted: api_token, tenants, device credentials
└── tenants/                        # Auto-generated on apply
    └── <tenant_name>/
        └── terragrunt.hcl          # Points to managed_tenant_resources module
```

### Supported Regions

| Region | Directory | Base URL |
|--------|-----------|----------|
| US     | `prod/`   | `https://us.manage.security.cisco.com` |
| EU     | `prodeu/` | `https://eu.manage.security.cisco.com` |
| APJ    | `prodapj/`| `https://apj.manage.security.cisco.com` |
| IN     | `prodin/` | `https://in.manage.security.cisco.com` |
| UAE    | `produae/`| `https://uae.manage.security.cisco.com` |

## How It Works

```
secrets.sops.json (encrypted)
  │
  │  Terragrunt decrypts at runtime
  ▼
MSP Portal Stack (terragrunt apply)
  ├── Creates/imports tenants
  ├── Provisions automation user per tenant
  ├── Generates API tokens
  ├── Auto-generates tenant stack directories
  │
  ▼
Tenant Stack (terragrunt apply)
  ├── Pulls api_token + firewalls config via dependency block
  ├── Provisions cdFMC
  ├── Onboards ASA devices
  └── Onboards FTD devices (register via SSH, complete onboarding)
```

1. Each **MSP portal stack** reads its configuration from an encrypted `secrets.sops.json`. This file contains the portal API token, tenant definitions, and device credentials.
2. On `terragrunt apply`, the portal stack creates/imports tenants, provisions automation users, generates API tokens, and **auto-generates a Terragrunt stack directory** per tenant.
3. Each **tenant stack** uses a Terragrunt `dependency` block to pull its API token and firewalls config from the portal stack outputs. No secrets are written to disk.
4. Tenant stacks point to the `managed_tenant_resources` module, which provisions a cdFMC, onboards ASA devices, and registers + onboards FTD devices.

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5
- [Terragrunt](https://terragrunt.gruntwork.io/docs/getting-started/install/) >= 0.50
- [SOPS](https://github.com/getsops/sops) >= 3.8
- [age](https://github.com/FiloSottile/age) for encryption key management
- [sshpass](https://github.com/hudochenkov/sshpass) — required for FTD onboarding (SSH registration)

```bash
# macOS
brew install terraform terragrunt sops age
brew install hudochenkov/sshpass/sshpass
```

## Initial Setup

### 1. Generate an AGE key (first-time only)

```bash
mkdir -p ~/.sops
age-keygen -o ~/.sops/age-key.txt
```

Note the public key from the output (starts with `age1...`).

### 2. Configure SOPS

Update `.sops.yaml` in the repo root with your AGE public key:

```yaml
creation_rules:
  - path_regex: \.sops\.json$
    age: "age1..."  # your public key here
```

### 3. Set environment variables

Add these to your shell profile (`.zshrc`, `.bashrc`, etc.):

```bash
export SOPS_AGE_KEY_FILE=~/.sops/age-key.txt
export EDITOR="code --wait"  # or your preferred editor
```

## Secrets Management

All sensitive data is stored in `secrets.sops.json` per portal, encrypted with SOPS + AGE. This includes:

- **`api_token`** — MSP portal API token
- **`managed_tenants`** — Tenants to create (with display name, optional firewalls + credentials)
- **`managed_tenants_to_import`** — Existing tenants to adopt (with optional firewalls + credentials)

### secrets.sops.json structure

```json
{
  "api_token": "eyJra...",
  "managed_tenants": [
    {
      "name": "my-new-tenant",
      "display_name": "My New Tenant"
    }
  ],
  "managed_tenants_to_import": [
    {
      "name": "CDO_cisco-bladerunner__t8z7sq",
      "firewalls": {
        "asas": [
          {
            "name": "my-asa",
            "connector_type": "CDG",
            "socket_address": "10.0.0.1:443",
            "username": "admin",
            "password": "s3cret!",
            "ignore_certificate": true,
            "labels": ["site-a"]
          }
        ],
        "ftds": [
          {
            "name": "branch-ftd-01",
            "licenses": ["BASE", "THREAT", "MALWARE"],
            "virtual": true,
            "performance_tier": "FTDv10",
            "ip_address": "10.0.0.2",
            "password": "FtdP@ss1",
            "bastion_host": "jump.example.com",
            "bastion_port": 22,
            "bastion_username": "jumpuser",
            "bastion_password": "b@stion!"
          }
        ]
      }
    },
    {
      "name": "CDO_some-other-tenant__xyz123"
    }
  ]
}
```

### ASA device fields

| Field | Required | Description |
|-------|----------|-------------|
| `name` | Yes | Device display name |
| `connector_type` | Yes | `CDG` (Cloud Connector) or `SDC` (Secure Device Connector) |
| `socket_address` | Yes | Device address in `host:port` format |
| `username` | Yes | Device login username |
| `password` | Yes | Device login password |
| `ignore_certificate` | Yes | Skip certificate validation on onboard |
| `connector_name` | No | SDC name (required when `connector_type` is `SDC`, ignored for `CDG`) |
| `labels` | No | List of labels |
| `grouped_labels` | No | Map of label groups |

### FTD device fields

| Field | Required | Description |
|-------|----------|-------------|
| `name` | Yes | Device display name (must be unique) |
| `licenses` | Yes | Set of licenses: `BASE`, `CARRIER`, `THREAT`, `MALWARE`, `URLFilter` |
| `virtual` | Yes | `true` for FTDv, `false` for physical FTD |
| `performance_tier` | No | FTDv tier: `FTDv5`, `FTDv10`, `FTDv20`, `FTDv30`, `FTDv50`, `FTDv100`, `FTDv` (ignored for physical) |
| `ip_address` | Yes | IP address for SSH to paste the registration command |
| `password` | Yes | FTD CLI password (username is always `admin`) |
| `bastion_host` | No | Jump host address (if FTD is not directly reachable) |
| `bastion_port` | No | Jump host SSH port (default: `22`) |
| `bastion_username` | No | Jump host SSH username (required when `bastion_host` is set) |
| `bastion_password` | No | Jump host SSH password (required when `bastion_host` is set) |
| `labels` | No | List of labels |
| `grouped_labels` | No | Map of label groups |

### Editing secrets

```bash
sops <region>/<portal_name>/secrets.sops.json
```

This decrypts the file in `$EDITOR`. On save + close, SOPS re-encrypts automatically.

### Creating a new secrets file

```bash
cat > <region>/<portal_name>/secrets.sops.json << 'EOF'
{
  "api_token": "your-token-here",
  "managed_tenants": [],
  "managed_tenants_to_import": []
}
EOF
sops --encrypt --in-place <region>/<portal_name>/secrets.sops.json
```

Encrypted files are safe to commit to git.

## Usage

### Apply a single portal

```bash
terragrunt apply --terragrunt-working-dir prod/scc_msp_demo_manager
```

### Apply everything (all portals + tenant stacks)

```bash
terragrunt run-all apply
```

### Apply with approval prompts

```bash
terragrunt run-all apply --terragrunt-no-auto-approve
```

### Plan (dry run)

Replace `apply` with `plan` in any of the above.

### Apply a single tenant's resources

After the portal stack has been applied:

```bash
terragrunt apply --terragrunt-working-dir prod/scc_msp_demo_manager/tenants/<tenant_name>
```

## Workflows

### Creating a new tenant

1. Edit the portal's `secrets.sops.json`:
   ```bash
   sops prod/scc_msp_demo_manager/secrets.sops.json
   ```

2. Add an entry to `managed_tenants`:
   ```json
   {
     "name": "my-new-tenant",
     "display_name": "My New Tenant"
   }
   ```

3. Apply the portal stack:
   ```bash
   terragrunt apply --terragrunt-working-dir prod/scc_msp_demo_manager
   ```

4. This will:
   - Create the tenant in the MSP portal
   - Create an automation user with `ROLE_SUPER_ADMIN`
   - Generate an API token
   - Auto-generate a tenant stack at `prod/scc_msp_demo_manager/tenants/<tenant_name>/`

5. Apply the tenant stack to provision its resources (cdFMC, ASA devices):
   ```bash
   terragrunt apply --terragrunt-working-dir prod/scc_msp_demo_manager/tenants/<tenant_name>
   ```

### Importing an existing tenant

1. Get the tenant's API name (the `name` field from the MSP API, e.g., `CDO_cisco-bladerunner__t8z7sq`).

2. Edit the portal's `secrets.sops.json` and add an entry to `managed_tenants_to_import`:
   ```json
   {
     "name": "CDO_cisco-bladerunner__t8z7sq"
   }
   ```

3. Apply the portal stack. A tenant stack directory will be auto-generated.

### Adding firewalls to a tenant

1. Edit the portal's `secrets.sops.json` and add a `firewalls` block to the tenant entry:
   ```json
   {
     "name": "CDO_cisco-bladerunner__t8z7sq",
     "firewalls": {
       "asas": [
         {
           "name": "branch-asa-01",
           "connector_type": "CDG",
           "socket_address": "203.0.113.10:443",
           "username": "admin",
           "password": "s3cret!",
           "ignore_certificate": true
         }
       ],
       "ftds": [
         {
           "name": "branch-ftd-01",
           "licenses": ["BASE", "THREAT", "MALWARE"],
           "virtual": true,
           "performance_tier": "FTDv10",
           "ip_address": "10.0.0.2",
           "password": "FtdP@ss1",
           "bastion_host": "jump.example.com",
           "bastion_port": 22,
           "bastion_username": "jumpuser",
           "bastion_password": "b@stion!"
         }
       ]
     }
   }
   ```

2. Apply the portal stack (to update outputs), then apply the tenant stack.

**FTD onboarding flow:** When the tenant stack is applied, Terraform will:
1. Create an FTD device entry in SCC Firewall Manager (generates a registration command)
2. SSH to the FTD (directly or via bastion) and paste the registration command
3. Wait for onboarding to complete via `sccfm_ftd_device_onboarding`

The access policy is automatically set to "Default Access Control Policy" via the cdFMC (using the [CiscoDevNet/fmc](https://registry.terraform.io/providers/CiscoDevNet/fmc/latest) provider).

### Adding a new MSP portal

1. Create the directory:
   ```bash
   mkdir -p <region>/<portal_name>
   ```

2. Create `terragrunt.hcl`:
   ```hcl
   include "root" {
     path   = find_in_parent_folders("root.hcl")
     expose = true
   }

   locals {
     secrets = jsondecode(sops_decrypt_file("${get_terragrunt_dir()}/secrets.sops.json"))
   }

   terraform {
     source = "${get_repo_root()}"
   }

   inputs = {
     portal_name               = include.root.locals.portal_name
     api_token                 = local.secrets.api_token
     repo_root                 = get_repo_root()
     managed_tenants           = try(local.secrets.managed_tenants, [])
     managed_tenants_to_import = try(local.secrets.managed_tenants_to_import, [])
   }
   ```

3. Create `terraform.tfvars` with non-sensitive config:
   ```hcl
   base_url = "https://us.manage.security.cisco.com"

   msp_portal_users = [
     {
       name       = "user@example.com"
       first_name = "First"
       last_name  = "Last"
       role       = "ROLE_SUPER_ADMIN"
     },
   ]
   ```

4. Create and encrypt `secrets.sops.json`:
   ```bash
   cat > <region>/<portal_name>/secrets.sops.json << 'EOF'
   {
     "api_token": "your-token-here",
     "managed_tenants": [],
     "managed_tenants_to_import": []
   }
   EOF
   sops --encrypt --in-place <region>/<portal_name>/secrets.sops.json
   ```

### Adding a new region/environment

1. Create a top-level directory (e.g., `prodeu/`).
2. Add the region mapping in `tenant_stacks.tf` → `region_to_stack` and `region_to_base_url`.
3. Add portal directories inside it.

## Architecture Notes

- **`root.hcl`** contains the shared Terragrunt config (backend, path parsing). The root `terragrunt.hcl` only has `skip = true` to enable `terragrunt run-all` discovery.
- **`tenant_stacks.tf`** dynamically generates a `terragrunt.hcl` per tenant using `local_file`. These files use `dependency` blocks to pull secrets from the parent portal stack.
- The **sccfm provider** uses a create-or-adopt pattern: `sccfm_user` catches HTTP 409 Conflict and reads the existing user. `sccfm_cdfmc` and `sccfm_asa_device` try a read first and only create if not found. This makes applies idempotent.
- The **FMC provider** ([CiscoDevNet/fmc](https://registry.terraform.io/providers/CiscoDevNet/fmc/latest) v2.0.0) is used in `managed_tenant_resources` to look up the "Default Access Control Policy" from the cdFMC. It authenticates with the same API token as the sccfm provider.
- **FTD onboarding** uses a `local-exec` provisioner with `scripts/ftd_register.sh` to SSH into the FTD CLI (optionally via a bastion host) and paste the registration command generated by `sccfm_ftd_device`. The `sccfm_ftd_device_onboarding` resource then waits for the device to finish registering.
- All sensitive data (API tokens, tenant lists with credentials) lives in SOPS-encrypted `secrets.sops.json` files. Non-sensitive config (`base_url`, `msp_portal_users`) stays in `terraform.tfvars`.
