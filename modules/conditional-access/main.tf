# Break-glass-safe Microsoft Entra Conditional Access policy requiring standard MFA
# (built_in_controls = ["mfa"]), which is satisfied by Microsoft Entra External Authentication
# Methods (23Pass 3FA/4FA). Note: Entra built-in Authentication Strength grant controls do not
# currently satisfy External Authentication Methods.

resource "azuread_conditional_access_policy" "require_mfa" {
  display_name = var.display_name
  state        = var.state

  conditions {
    client_app_types = var.client_app_types

    applications {
      included_applications = var.included_applications
      excluded_applications = var.excluded_applications
    }

    users {
      included_users  = var.included_users
      included_groups = var.included_groups
      included_roles  = var.included_roles
      excluded_users  = var.excluded_users
      excluded_groups = var.excluded_groups
      excluded_roles  = var.excluded_roles
    }
  }

  grant_controls {
    operator          = "OR"
    built_in_controls = ["mfa"]
  }

  dynamic "session_controls" {
    for_each = var.sign_in_frequency_hours != null ? [1] : []
    content {
      sign_in_frequency        = var.sign_in_frequency_hours
      sign_in_frequency_period = "hours"
    }
  }

  lifecycle {
    precondition {
      condition     = length(var.included_users) > 0 || length(var.included_groups) > 0 || length(var.included_roles) > 0
      error_message = "Specify at least one target in included_users, included_groups, or included_roles."
    }

    precondition {
      condition     = var.state != "enabled" || length(var.excluded_users) > 0 || length(var.excluded_groups) > 0 || var.allow_no_break_glass_exclusion
      error_message = "Refusing to enable Conditional Access policy without break-glass exclusions. Provide excluded_users or excluded_groups, keep state = \"enabledForReportingButNotEnforced\", or explicitly set allow_no_break_glass_exclusion = true."
    }
  }
}
