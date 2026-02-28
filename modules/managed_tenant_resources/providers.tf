terraform {
  required_providers {
    sccfm = {
      source  = "CiscoDevNet/sccfm"
      version = "0.4.2"
    }
    fmc = {
      source  = "CiscoDevNet/fmc"
      version = "2.0.0"
    }
  }
}

provider "sccfm" {
  base_url  = var.base_url
  api_token = var.api_token
}

provider "fmc" {
  url   = "https://${sccfm_cdfmc.cdfmc.hostname}"
  token = var.api_token
}
