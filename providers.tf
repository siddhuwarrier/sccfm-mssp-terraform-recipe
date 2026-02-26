terraform {
  required_providers {
    sccfm = {
      source  = "CiscoDevNet/sccfm"
      version = "0.3.2"
    }
  }
}

provider "sccfm" {
  base_url  = var.base_url
  api_token = var.api_token
}
