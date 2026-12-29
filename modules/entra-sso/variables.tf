variable "org_slug" {
  type        = string
  nullable    = false
  description = "Your 23Pass organisation slug (found in 23Pass Dashboard -> Enterprise SSO)."

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,62}[a-z0-9]$", var.org_slug))
    error_message = "org_slug must be lowercase alphanumeric with hyphens (2 to 64 characters)."
  }
}

variable "display_name" {
  type        = string
  default     = null
  description = "Display name of the Microsoft Entra Enterprise Application for 23Pass. Defaults to \"23Pass (<org_slug>)\"."
}

variable "protocol" {
  type        = string
  default     = "oidc"
  description = "Enterprise SSO protocol: \"oidc\" (recommended with Workload Identity Federation for zero static secrets) or \"saml\" (secretless SAML 2.0 Non-Gallery Enterprise App)."

  validation {
    condition     = contains(["oidc", "saml"], var.protocol)
    error_message = "protocol must be either \"oidc\" or \"saml\"."
  }
}

variable "pass23_app_origin" {
  type        = string
  default     = "https://app.23pass.com.au"
  description = "Canonical origin URL of the 23Pass Dashboard."

  validation {
    condition     = can(regex("^https://[^/]+$", var.pass23_app_origin))
    error_message = "pass23_app_origin must be an HTTPS origin without a trailing slash (e.g. https://app.23pass.com.au)."
  }
}

variable "workload_identity_subject" {
  type        = string
  default     = null
  description = "23Pass runtime Workload Identity Federation subject ID (shown in 23Pass Dashboard -> Enterprise SSO -> Microsoft Entra ID). When set in \"oidc\" mode, creates a secretless Entra Federated Identity Credential."
}

variable "wif_issuer" {
  type        = string
  default     = "https://accounts.google.com"
  description = "OIDC token issuer for Workload Identity Federation."
}

variable "wif_audience" {
  type        = string
  default     = "api://AzureADTokenExchange"
  description = "Expected audience for the Microsoft Entra Federated Identity Credential."
}

variable "app_role_assignment_required" {
  type        = bool
  default     = true
  description = "Require explicit user or group assignment in Entra Enterprise Applications before users can sign in to 23Pass, 23Verify, and 23Vault."
}

variable "group_membership_claims" {
  type        = list(string)
  default     = ["SecurityGroup"]
  description = "Group membership claims emitted in Entra ID tokens (in addition to App Roles). Set to [\"None\"] if relying solely on Entra App Roles."
}

variable "hide_from_my_apps" {
  type        = bool
  default     = false
  description = "Hide the 23Pass Enterprise Application from Microsoft 365 App Launcher and Entra My Apps."
}

variable "saml_identifier_uris" {
  type        = list(string)
  default     = []
  description = "Optional Identifier URIs to attach in \"saml\" mode. Leave empty when using Entra SAML blade / Non-Gallery template binding if the SP domain is not verified in your Entra tenant."
}

variable "group_role_assignments" {
  type = map(object({
    group_object_id = string
    app_role_value  = string
  }))
  default     = {}
  description = "Optional map of Entra security group assignments to 23Pass / 23Verify / 23Vault / 23AML App Roles. Allowed app_role_value values: 23pass-owners, 23pass-admins, 23pass-developers, 23pass-identity-operators, 23pass-auditors, 23pass-sso-admins, 23pass-billing-admins, 23pass-billing-viewers, 23pass-members, 23pass-verify-admins, 23pass-verify-viewers, 23pass-vault-admins, 23pass-vault-viewers, 23pass-aml-admins, 23pass-aml-viewers."

  validation {
    condition = alltrue([
      for k, v in var.group_role_assignments : contains([
        "23pass-owners",
        "23pass-admins",
        "23pass-developers",
        "23pass-identity-operators",
        "23pass-auditors",
        "23pass-sso-admins",
        "23pass-billing-admins",
        "23pass-billing-viewers",
        "23pass-members",
        "23pass-verify-admins",
        "23pass-verify-viewers",
        "23pass-vault-admins",
        "23pass-vault-viewers",
        "23pass-aml-admins",
        "23pass-aml-viewers",
      ], v.app_role_value) && can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", v.group_object_id))
    ])
    error_message = "Each group_role_assignments entry must specify a valid Entra group GUID and a supported 23Pass/23Verify/23Vault/23AML app_role_value."
  }
}

variable "create_verify_my_apps_tile" {
  type        = bool
  default     = false
  description = "Create a dedicated linked Enterprise Application tile for 23Verify in Microsoft 365 App Launcher / Entra My Apps."
}

variable "verify_app_url" {
  type        = string
  default     = "https://www.23verify.com.au/app"
  description = "Launch URL for the optional 23Verify Entra My Apps tile."

  validation {
    condition     = can(regex("^https://", var.verify_app_url))
    error_message = "verify_app_url must be a valid HTTPS URL."
  }
}

variable "verify_tile_display_name" {
  type        = string
  default     = "23Verify"
  description = "Display name for the optional 23Verify Entra My Apps tile."
}

variable "create_vault_my_apps_tile" {
  type        = bool
  default     = false
  description = "Create a dedicated linked Enterprise Application tile for 23Vault in Microsoft 365 App Launcher / Entra My Apps."
}

variable "vault_app_url" {
  type        = string
  default     = "https://www.23vault.com.au/app"
  description = "Launch URL for the optional 23Vault Entra My Apps tile."

  validation {
    condition     = can(regex("^https://", var.vault_app_url))
    error_message = "vault_app_url must be a valid HTTPS URL."
  }
}

variable "vault_tile_display_name" {
  type        = string
  default     = "23Vault"
  description = "Display name for the optional 23Vault Entra My Apps tile."
}

variable "owners" {
  type        = set(string)
  default     = []
  description = "Optional set of Entra object IDs assigned as owners of created App Registrations and Service Principals."
}
