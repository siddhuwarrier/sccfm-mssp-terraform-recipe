# MSSP Setup

Terragrunt project for provisioning tenants across multiple MSP portals using the [CiscoDevNet/sccfm](https://registry.terraform.io/providers/CiscoDevNet/sccfm/latest) Terraform provider.

## Project Structure

```
.sops.yaml                                          # SOPS encryption rules
terragrunt.hcl                                      # Root Terragrunt config (backend)
providers.tf                                        # Provider configuration
main.tf                                             # Root module (calls child modules)
variables.tf                                        # Root variable declarations
modules/
└── managed_tenants/                                # Module for tenant provisioning
    ├── main.tf
    └── variables.tf
prod/                                               # US region
└── scc_msp_demo_manager/
    ├── terragrunt.hcl                              # Includes root, wires up secrets
    ├── terraform.tfvars                            # Non-sensitive variables
    └── secrets.sops.json                           # SOPS-encrypted secrets (api_token)
prodapj/                                            # APJ region
└── scc_msp_demo_manager/
    ├── terragrunt.hcl
    ├── terraform.tfvars
    └── secrets.sops.json
```

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5
- [Terragrunt](https://terragrunt.gruntwork.io/docs/getting-started/install/) >= 0.50
- [SOPS](https://github.com/getsops/sops) >= 3.8
- [age](https://github.com/FiloSottile/age) (for encryption key management)

### macOS (Homebrew)

```bash
brew install terraform terragrunt sops age
```

## Initial Setup

### 1. Generate an AGE key (first-time only)

```bash
mkdir -p ~/.sops
age-keygen -o ~/.sops/age-key.txt
```

Note the public key from the output (starts with `age1...`).

### 2. Configure SOPS

Update `.sops.yaml` (in the repo root) and replace `<YOUR_AGE_PUBLIC_KEY>` with your AGE public key:

```yaml
creation_rules:
  - path_regex: \.sops\.json$
    age: "age1ql3z7hjy54pw3hyww5ayyfg7zqgvc7w3j2elw8zmrj2kg5sfn9aqmcac8p"  # example
```

### 3. Add your API tokens and encrypt

Edit each `secrets.sops.json` with your real token, then encrypt:

```bash
export SOPS_AGE_KEY_FILE=~/.sops/age-key.txt

# Edit in plaintext first
vim prod/scc_msp_demo_manager/secrets.sops.json
vim prodapj/scc_msp_demo_manager/secrets.sops.json

# Encrypt in place
sops --encrypt --in-place prod/scc_msp_demo_manager/secrets.sops.json
sops --encrypt --in-place prodapj/scc_msp_demo_manager/secrets.sops.json
```

Once encrypted, `secrets.sops.json` files are safe to commit to git. Terragrunt decrypts them automatically at runtime.

### 4. Edit encrypted secrets later

```bash
export SOPS_AGE_KEY_FILE=~/.sops/age-key.txt
sops prod/scc_msp_demo_manager/secrets.sops.json
```

This opens the file decrypted in your `$EDITOR`, then re-encrypts on save.

## Usage

### Apply a single portal

```bash
cd prod/scc_msp_demo_manager
export SOPS_AGE_KEY_FILE=~/.sops/age-key.txt
terragrunt apply
```

### Apply all portals in an environment

```bash
cd prod
export SOPS_AGE_KEY_FILE=~/.sops/age-key.txt
terragrunt run-all apply
```

### Apply everything

```bash
export SOPS_AGE_KEY_FILE=~/.sops/age-key.txt
terragrunt run-all apply
```

### Plan (dry run)

Replace `apply` with `plan` in any of the commands above.

## Adding a New MSP Portal

1. Create a new directory under the appropriate environment:
   ```bash
   mkdir -p <environment>/<portal_name>
   ```

2. Add a `terragrunt.hcl`:
   ```hcl
   include "root" {
     path = find_in_parent_folders()
   }

   locals {
     secrets = jsondecode(sops_decrypt_file("${get_terragrunt_dir()}/secrets.sops.json"))
   }

   terraform {
     source = "${get_repo_root()}"
   }

   inputs = {
     api_token = local.secrets.api_token
   }
   ```

3. Add a `terraform.tfvars` with the portal's base URL and tenants:
   ```hcl
   base_url = "https://api.us.security.cisco.com/firewall"

   managed_tenants = [
     {
       name         = "my-tenant"
       display_name = "My Tenant"
     },
   ]
   ```

4. Add a `secrets.sops.json` with the API token, then encrypt it:
   ```json
   {
     "api_token": "your-token-here"
   }
   ```
   ```bash
   sops --encrypt --in-place <environment>/<portal_name>/secrets.sops.json
   ```

## Adding a New Environment

Create a new top-level directory (e.g., `prodeu/`) and add portal directories inside it. The root `terragrunt.hcl` automatically parses the environment name from the path.

## Adding a New Module

1. Create your module under `modules/<module_name>/` with its own `main.tf` and `variables.tf`.
2. Add a `module` block in the root `main.tf` to call it.
3. Add corresponding variables in the root `variables.tf`.
4. Populate the new variables in each portal's `terraform.tfvars`.
