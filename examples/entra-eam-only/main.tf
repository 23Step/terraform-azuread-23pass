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

variable "entra_tenant_id" {
  type        = string
  description = "Target Microsoft Entra Tenant ID (GUID)."
}

variable "pass23_oidc_client_id" {
  type        = string
  description = "23Pass OIDC 3FA Provider client_id (Microsoft Entra ID preset)."
}

variable "pilot_group_object_id" {
  type        = string
  description = "Microsoft Entra security group Object ID enabled for 23Pass External MFA."
}

variable "break_glass_group_object_id" {
  type        = string
  description = "Microsoft Entra security group Object ID excluded from 23Pass External MFA."
}

module "entra_eam" {
  source = "../../modules/entra-eam"

  pass23_oidc_client_id    = var.pass23_oidc_client_id
  display_name             = "23Pass Verified 3FA"
  include_group_object_ids = [var.pilot_group_object_id]
  exclude_group_object_ids = [var.break_glass_group_object_id]
}

output "pass23_pinning_summary" {
  description = "Paste entra_tenant_id and entra_app_id into your 23Pass Entra EAM client."
  value       = module.entra_eam.pass23_pinning_summary
}
