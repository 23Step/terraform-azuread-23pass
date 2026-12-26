mock_provider "azuread" {
  mock_resource "azuread_conditional_access_policy" {
    defaults = {
      id = "ca-policy-mock-1"
    }
  }
}

run "ca_defaults_to_report_only_with_mfa_control" {
  command = apply

  module {
    source = "./modules/conditional-access"
  }

  variables {
    included_groups         = ["11111111-1111-4111-8111-111111111111"]
    excluded_groups         = ["22222222-2222-4222-8222-222222222222"]
    sign_in_frequency_hours = 12
  }

  assert {
    condition     = azuread_conditional_access_policy.require_mfa.state == "enabledForReportingButNotEnforced"
    error_message = "Conditional Access policy must default to report-only mode."
  }

  assert {
    condition     = contains(azuread_conditional_access_policy.require_mfa.grant_controls[0].built_in_controls, "mfa")
    error_message = "Conditional Access policy must require standard MFA built-in control for EAM compatibility."
  }

  assert {
    condition     = azuread_conditional_access_policy.require_mfa.session_controls[0].sign_in_frequency == 12
    error_message = "Expected sign-in frequency of 12 hours."
  }

  assert {
    condition     = output.state == "enabledForReportingButNotEnforced"
    error_message = "Expected state output to match report-only state."
  }
}

run "ca_blocks_enabled_without_break_glass" {
  command = plan

  module {
    source = "./modules/conditional-access"
  }

  variables {
    state          = "enabled"
    included_users = ["All"]
  }

  expect_failures = [
    azuread_conditional_access_policy.require_mfa,
  ]
}

run "ca_allows_enabled_with_break_glass_group" {
  command = apply

  module {
    source = "./modules/conditional-access"
  }

  variables {
    state           = "enabled"
    included_users  = ["All"]
    excluded_groups = ["22222222-2222-4222-8222-222222222222"]
  }

  assert {
    condition     = azuread_conditional_access_policy.require_mfa.state == "enabled"
    error_message = "Expected enabled policy when break-glass group exclusion is provided."
  }
}

run "ca_rejects_empty_included_targets" {
  command = plan

  module {
    source = "./modules/conditional-access"
  }

  variables {
    state = "enabledForReportingButNotEnforced"
  }

  expect_failures = [
    azuread_conditional_access_policy.require_mfa,
  ]
}
