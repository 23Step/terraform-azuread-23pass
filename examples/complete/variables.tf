variable "entra_tenant_id" {
  type        = string
  description = "Target Microsoft Entra Tenant ID (GUID)."
}

variable "pass23_oidc_client_id" {
  type        = string
  description = "23Pass OIDC 3FA Provider client_id (Microsoft Entra ID preset)."
}

variable "pass23_org_slug" {
  type        = string
  description = "23Pass organisation slug."
}

variable "pass23_wif_subject" {
  type        = string
  description = "23Pass runtime Workload Identity Federation subject ID (from 23Pass Dashboard -> Enterprise SSO)."
}

variable "pilot_group_object_id" {
  type        = string
  description = "Microsoft Entra security group Object ID for the phased MFA pilot."
}

variable "break_glass_group_object_id" {
  type        = string
  description = "Microsoft Entra security group Object ID for emergency / break-glass accounts."
}

variable "helpdesk_group_object_id" {
  type        = string
  description = "Microsoft Entra security group Object ID assigned to 23Verify Admins."
}

variable "vault_admins_group_object_id" {
  type        = string
  description = "Microsoft Entra security group Object ID assigned to 23Vault Admins."
}
