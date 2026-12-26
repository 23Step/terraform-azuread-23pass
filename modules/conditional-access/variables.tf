variable "display_name" {
  type        = string
  default     = "23Pass - Require Verified MFA (Entra EAM)"
  description = "Display name of the Microsoft Entra Conditional Access policy."
}

variable "state" {
  type        = string
  default     = "enabledForReportingButNotEnforced"
  description = "Policy enforcement state. Defaults to report-only (\"enabledForReportingButNotEnforced\") for safe MSP rollout. Allowed: \"enabledForReportingButNotEnforced\", \"enabled\", \"disabled\"."

  validation {
    condition     = contains(["enabledForReportingButNotEnforced", "enabled", "disabled"], var.state)
    error_message = "state must be \"enabledForReportingButNotEnforced\", \"enabled\", or \"disabled\"."
  }
}

variable "included_users" {
  type        = list(string)
  default     = []
  description = "User Object IDs or \"All\" / \"GuestsOrExternalUsers\" included in the policy. Leave empty when scoping by included_groups or included_roles."
}

variable "included_groups" {
  type        = list(string)
  default     = []
  description = "Security group Object IDs included in the policy (recommended for phased pilot rollouts)."
}

variable "included_roles" {
  type        = list(string)
  default     = []
  description = "Entra directory role template IDs included in the policy (for example, Global Administrator \"62e90394-69f5-4237-9190-012177145e10\")."
}

variable "excluded_users" {
  type        = list(string)
  default     = []
  description = "Break-glass / emergency access user Object IDs excluded from the policy."
}

variable "excluded_groups" {
  type        = list(string)
  default     = []
  description = "Break-glass / emergency access security group Object IDs excluded from the policy."
}

variable "excluded_roles" {
  type        = list(string)
  default     = []
  description = "Optional Entra directory role template IDs excluded from the policy."
}

variable "allow_no_break_glass_exclusion" {
  type        = bool
  default     = false
  description = "Safety override. By default, setting state = \"enabled\" without at least one entry in excluded_users or excluded_groups fails validation to prevent tenant lockout."
}

variable "included_applications" {
  type        = list(string)
  default     = ["Office365"]
  description = "Target cloud applications. Defaults to [\"Office365\"]; set to [\"All\"] or specific app IDs (for example, Microsoft Admin Portals or 23Pass Enterprise App ID)."

  validation {
    condition     = length(var.included_applications) > 0
    error_message = "included_applications must contain at least one target application (e.g. \"Office365\" or \"All\")."
  }
}

variable "excluded_applications" {
  type        = list(string)
  default     = []
  description = "Optional cloud application IDs excluded from the policy."
}

variable "client_app_types" {
  type        = list(string)
  default     = ["browser", "mobileAppsAndDesktopClients"]
  description = "Client app types targeted by the policy."

  validation {
    condition = length(var.client_app_types) > 0 && alltrue([
      for t in var.client_app_types : contains(["all", "browser", "mobileAppsAndDesktopClients", "exchangeActiveSync", "easSupported", "other"], t)
    ])
    error_message = "client_app_types must contain valid Entra client app type values."
  }
}

variable "sign_in_frequency_hours" {
  type        = number
  default     = null
  description = "Optional re-authentication sign-in frequency in hours (1 to 240). Recommended for privileged admin or M365 high-risk policies."

  validation {
    condition     = var.sign_in_frequency_hours == null ? true : (var.sign_in_frequency_hours >= 1 && var.sign_in_frequency_hours <= 240 && floor(var.sign_in_frequency_hours) == var.sign_in_frequency_hours)
    error_message = "sign_in_frequency_hours must be null or an integer between 1 and 240."
  }
}
