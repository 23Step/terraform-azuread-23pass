terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azuread = {
      source  = "hashicorp/azuread"
      version = ">= 3.0.0, < 4.0.0"
    }
    msgraph = {
      source  = "microsoft/msgraph"
      version = ">= 0.3.0, < 1.0.0"
    }
  }
}

provider "azuread" {
  tenant_id = var.entra_tenant_id
}

provider "msgraph" {
  tenant_id = var.entra_tenant_id
}
