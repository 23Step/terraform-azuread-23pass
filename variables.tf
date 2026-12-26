# ---------------------------------------------------------------------------
# Feature Toggles
# ---------------------------------------------------------------------------

variable "enable_entra_eam" {
  type        = bool
  default     = true
  description = "Deploy 23Pass as a Microsoft Entra ID External Authentication Method (EAM) for verified 3FA/4FA."
}

variable "enable_entra_sso" {
  type        = bool
  default     = false
  description = "Deploy a secretless Microsoft Entra ID Enterprise Application for 23Pass, 23Verify, and 23Vault SSO."
}

variable "enable_conditional_access" {
  type        = bool
  default     = false
  description = "Deploy a break-glass-safe Microsoft Entra Conditional Access policy requiring MFA (satisfied by 23Pass EAM). Defaults to report-only mode."
}

variable "owners" {
  type        = set(string)
  default     = []
  description = "Optional set of Entra object IDs assigned as owners of created App Registrations and Service Principals."
}

# ---------------------------------------------------------------------------
# Entra EAM Inputs (used when enable_entra_eam = true)
# ---------------------------------------------------------------------------

variable "eam_pass23_oidc_client_id" {
  type        = string
  default     = null
  description = "23Pass OIDC Provider client_id (required when enable_entra_eam = true)."
}

variable "eam_display_name" {
  type        = string
  default     = "23Pass Verified 3FA"
  description = "Display name shown to users during Entra MFA prompts (immutable after creation)."
}

variable "eam_state" {
  type        = string
  default     = "enabled"
  description = "State of the Entra EAM policy: \"enabled\" or \"disabled\"."
}

variable "eam_discovery_url" {
  type        = string
  default     = "https://auth.23pass.com/.well-known/openid-configuration"
  description = "23Pass OIDC Discovery URL for Entra EAM."
}

variable "eam_pass23_authorize_endpoint" {
  type        = string
  default     = "https://auth.23pass.com/oidc/authorize"
  description = "23Pass OIDC authorization endpoint used as the Web Redirect URI for the EAM App Registration."
}

variable "eam_existing_entra_app_id" {
  type        = string
  default     = null
  description = "Optional existing Entra App Registration Client ID (GUID) to reuse instead of creating a new one."
}

variable "eam_entra_app_display_name" {
  type        = string
  default     = "23Pass External Authentication Method"
  description = "Display name for the created Entra EAM App Registration."
}

variable "eam_entra_app_sign_in_audience" {
  type        = string
  default     = "AzureADMyOrg"
  description = "Sign-in audience for the EAM App Registration (\"AzureADMyOrg\" or \"AzureADMultipleOrgs\")."
}

variable "eam_grant_admin_consent" {
  type        = bool
  default     = true
  description = "Grant tenant-wide admin consent for minimal openid/profile scopes on the EAM Service Principal."
}

variable "eam_include_all_users" {
  type        = bool
  default     = false
  description = "Enable 23Pass EAM for all users in the Entra tenant."
}

variable "eam_include_group_object_ids" {
  type        = list(string)
  default     = []
  description = "Entra security group Object IDs enabled for 23Pass EAM (used when eam_include_all_users = false)."
}

variable "eam_exclude_group_object_ids" {
  type        = list(string)
  default     = []
  description = "Entra security group Object IDs excluded from 23Pass EAM (for example, break-glass groups)."
}

# ---------------------------------------------------------------------------
# Entra SSO & My Apps Tile Inputs (used when enable_entra_sso = true)
# ---------------------------------------------------------------------------

variable "sso_org_slug" {
  type        = string
  default     = null
  description = "23Pass organisation slug (required when enable_entra_sso = true)."
}

variable "sso_display_name" {
  type        = string
  default     = null
  description = "Optional display name for the 23Pass Entra Enterprise Application."
}

variable "sso_protocol" {
  type        = string
  default     = "oidc"
  description = "Enterprise SSO protocol: \"oidc\" (recommended with Workload Identity Federation) or \"saml\"."
}

variable "sso_pass23_app_origin" {
  type        = string
  default     = "https://app.23pass.com.au"
  description = "Canonical origin URL of the 23Pass Dashboard."
}

variable "sso_workload_identity_subject" {
  type        = string
  default     = null
  description = "23Pass runtime Workload Identity Federation subject ID for secretless OIDC client authentication."
}

variable "sso_app_role_assignment_required" {
  type        = bool
  default     = true
  description = "Require explicit Entra user or group assignment on the 23Pass Enterprise App."
}

variable "sso_group_role_assignments" {
  type = map(object({
    group_object_id = string
    app_role_value  = string
  }))
  default     = {}
  description = "Optional map of Entra security groups assigned to 23Pass, 23Verify, or 23Vault App Roles."
}

variable "sso_create_verify_my_apps_tile" {
  type        = bool
  default     = false
  description = "Create a dedicated 23Verify tile in Microsoft 365 App Launcher / Entra My Apps."
}

variable "sso_verify_app_url" {
  type        = string
  default     = "https://www.23verify.com.au/app"
  description = "Launch URL for the optional 23Verify My Apps tile."
}

variable "sso_create_vault_my_apps_tile" {
  type        = bool
  default     = false
  description = "Create a dedicated 23Vault tile in Microsoft 365 App Launcher / Entra My Apps."
}

variable "sso_vault_app_url" {
  type        = string
  default     = "https://www.23vault.com.au/app"
  description = "Launch URL for the optional 23Vault My Apps tile."
}

# ---------------------------------------------------------------------------
# Conditional Access Inputs (used when enable_conditional_access = true)
# ---------------------------------------------------------------------------

variable "ca_display_name" {
  type        = string
  default     = "23Pass - Require Verified MFA (Entra EAM)"
  description = "Display name of the Microsoft Entra Conditional Access policy."
}

variable "ca_state" {
  type        = string
  default     = "enabledForReportingButNotEnforced"
  description = "Conditional Access policy state. Defaults to report-only (\"enabledForReportingButNotEnforced\")."
}

variable "ca_included_users" {
  type        = list(string)
  default     = []
  description = "Users included in the Conditional Access policy (for example, [\"All\"])."
}

variable "ca_included_groups" {
  type        = list(string)
  default     = []
  description = "Security group Object IDs included in the Conditional Access policy."
}

variable "ca_included_roles" {
  type        = list(string)
  default     = []
  description = "Entra directory role template IDs included in the Conditional Access policy."
}

variable "ca_excluded_users" {
  type        = list(string)
  default     = []
  description = "Break-glass user Object IDs excluded from the Conditional Access policy."
}

variable "ca_excluded_groups" {
  type        = list(string)
  default     = []
  description = "Break-glass security group Object IDs excluded from the Conditional Access policy."
}

variable "ca_allow_no_break_glass_exclusion" {
  type        = bool
  default     = false
  description = "Safety override allowing state = \"enabled\" without break-glass exclusions (not recommended)."
}

variable "ca_included_applications" {
  type        = list(string)
  default     = ["Office365"]
  description = "Target cloud applications for the Conditional Access policy."
}

variable "ca_excluded_applications" {
  type        = list(string)
  default     = []
  description = "Optional cloud applications excluded from the Conditional Access policy."
}

variable "ca_sign_in_frequency_hours" {
  type        = number
  default     = null
  description = "Optional Conditional Access re-authentication frequency in hours."
}
