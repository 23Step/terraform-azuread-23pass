variable "pass23_oidc_client_id" {
  type        = string
  nullable    = false
  description = "The 23Pass OIDC Provider client_id (created in 23Pass Dashboard -> OIDC 3FA Provider -> Microsoft Entra ID preset)."

  validation {
    condition     = length(trimspace(var.pass23_oidc_client_id)) > 0
    error_message = "pass23_oidc_client_id must be a non-empty string."
  }
}

variable "display_name" {
  type        = string
  default     = "23Pass Verified 3FA"
  description = "Display name shown to Microsoft Entra ID users during MFA prompts. Note: Microsoft Graph treats displayName as immutable after creation."

  validation {
    condition     = length(trimspace(var.display_name)) >= 2 && length(trimspace(var.display_name)) <= 64
    error_message = "display_name must be between 2 and 64 characters."
  }
}

variable "state" {
  type        = string
  default     = "enabled"
  description = "State of the Entra External Authentication Method policy. Allowed values: \"enabled\" or \"disabled\"."

  validation {
    condition     = contains(["enabled", "disabled"], var.state)
    error_message = "state must be either \"enabled\" or \"disabled\"."
  }
}

variable "discovery_url" {
  type        = string
  default     = "https://auth.23pass.com/.well-known/openid-configuration"
  description = "23Pass OpenID Connect Discovery endpoint URL."

  validation {
    condition     = can(regex("^https://.+/.well-known/openid-configuration$", var.discovery_url))
    error_message = "discovery_url must be a valid HTTPS URL ending in /.well-known/openid-configuration."
  }
}

variable "pass23_authorize_endpoint" {
  type        = string
  default     = "https://auth.23pass.com/oidc/authorize"
  description = "23Pass OIDC authorization endpoint registered as the Web Redirect URI on the Entra EAM App Registration."

  validation {
    condition     = can(regex("^https://", var.pass23_authorize_endpoint))
    error_message = "pass23_authorize_endpoint must be a valid HTTPS URL."
  }
}

variable "existing_entra_app_id" {
  type        = string
  default     = null
  description = "Optional existing Microsoft Entra Application (client) ID (GUID) to reuse (for example, an MSP-owned multi-tenant EAM app registration). When null, this module creates a dedicated App Registration in the target tenant."

  validation {
    condition     = var.existing_entra_app_id == null || can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.existing_entra_app_id))
    error_message = "existing_entra_app_id must be a valid GUID or null."
  }
}

variable "entra_app_display_name" {
  type        = string
  default     = "23Pass External Authentication Method"
  description = "Display name for the Entra App Registration created when existing_entra_app_id is null."
}

variable "entra_app_sign_in_audience" {
  type        = string
  default     = "AzureADMyOrg"
  description = "Microsoft Entra sign-in audience for the EAM App Registration. Use \"AzureADMyOrg\" for single-tenant deployments or \"AzureADMultipleOrgs\" when hosting a shared MSP multi-tenant EAM application."

  validation {
    condition     = contains(["AzureADMyOrg", "AzureADMultipleOrgs"], var.entra_app_sign_in_audience)
    error_message = "entra_app_sign_in_audience must be \"AzureADMyOrg\" or \"AzureADMultipleOrgs\"."
  }
}

variable "grant_admin_consent" {
  type        = bool
  default     = true
  description = "Grant tenant-wide admin consent for minimal OIDC scopes (openid, profile) on the Entra EAM Service Principal. Requires Privileged Role Administrator / Application.ReadWrite.All + DelegatedPermissionGrant.ReadWrite.All. Entra EAM cannot be used until admin consent is granted."
}

variable "include_all_users" {
  type        = bool
  default     = false
  description = "Target all users in the Entra tenant (id = \"all_users\"). For phased MSP rollouts, keep false and specify pilot security groups in include_group_object_ids."
}

variable "include_group_object_ids" {
  type        = list(string)
  default     = []
  description = "List of Microsoft Entra security group Object IDs enabled to use 23Pass External MFA. Ignored when include_all_users is true."

  validation {
    condition = alltrue([
      for gid in var.include_group_object_ids : can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", gid))
    ])
    error_message = "All entries in include_group_object_ids must be valid Entra group GUIDs."
  }
}

variable "exclude_group_object_ids" {
  type        = list(string)
  default     = []
  description = "Optional list of Microsoft Entra security group Object IDs excluded from 23Pass External MFA (for example, break-glass / emergency access groups)."

  validation {
    condition = alltrue([
      for gid in var.exclude_group_object_ids : can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", gid))
    ])
    error_message = "All entries in exclude_group_object_ids must be valid Entra group GUIDs."
  }
}

variable "owners" {
  type        = set(string)
  default     = []
  description = "Optional set of Entra object IDs assigned as owners of the created EAM App Registration and Service Principal."
}
