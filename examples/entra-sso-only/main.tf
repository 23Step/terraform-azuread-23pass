terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azuread = {
      source  = "hashicorp/azuread"
      version = ">= 3.0.0, < 4.0.0"
    }
  }
}

provider "azuread" {
  tenant_id = var.entra_tenant_id
}

variable "entra_tenant_id" {
  type        = string
  description = "Target Microsoft Entra Tenant ID (GUID)."
}

variable "pass23_org_slug" {
  type        = string
  description = "23Pass organisation slug."
}

variable "pass23_wif_subject" {
  type        = string
  description = "23Pass runtime Workload Identity Federation subject ID."
}

module "entra_sso" {
  source = "../../modules/entra-sso"

  org_slug                   = var.pass23_org_slug
  protocol                   = "oidc"
  workload_identity_subject  = var.pass23_wif_subject
  create_verify_my_apps_tile = true
  create_vault_my_apps_tile  = true
}

output "client_id" {
  description = "Entra Application (client) ID to paste into 23Pass Enterprise SSO."
  value       = module.entra_sso.client_id
}

output "oidc_issuer_url" {
  description = "Entra v2.0 OIDC Issuer URL to paste into 23Pass Enterprise SSO."
  value       = module.entra_sso.oidc_issuer_url
}

output "app_role_ids" {
  description = "Published 23Pass, 23Verify, and 23Vault App Role IDs."
  value       = module.entra_sso.app_role_ids
}
