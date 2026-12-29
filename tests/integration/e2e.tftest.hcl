# Live Microsoft Entra ID P1 sandbox integration test suite.
# Invoked via:
#   terraform test -test-directory=tests/integration
#
# Authenticates secretlessly via GitHub Actions OIDC environment variables:
#   ARM_USE_OIDC=true
#   ARM_CLIENT_ID=<sandbox-app-client-id>
#   ARM_TENANT_ID=<sandbox-tenant-id>
#
# Pass run-scoped display names via TF_VAR_* (see .github/workflows/e2e-entra.yml)
# so every CI run is isolated and automatically torn down by `terraform test`.

provider "azuread" {}

provider "msgraph" {}

run "setup_ephemeral_groups" {
  command = apply

  module {
    source = "./tests/integration/setup"
  }

  assert {
    condition     = output.pilot_group_object_id != ""
    error_message = "Expected ephemeral pilot security group to be created."
  }

  assert {
    condition     = output.break_glass_group_object_id != ""
    error_message = "Expected ephemeral break-glass security group to be created."
  }
}

run "apply_complete_entra_baseline" {
  command = apply

  variables {
    enable_entra_eam             = true
    eam_include_all_users        = false
    eam_include_group_object_ids = [run.setup_ephemeral_groups.pilot_group_object_id]
    eam_exclude_group_object_ids = [run.setup_ephemeral_groups.break_glass_group_object_id]
    eam_grant_admin_consent      = true

    enable_entra_sso              = true
    sso_protocol                  = "oidc"
    sso_workload_identity_subject = "109876543210987654321"
    sso_group_role_assignments = {
      verify_pilot = {
        group_object_id = run.setup_ephemeral_groups.pilot_group_object_id
        app_role_value  = "23pass-verify-admins"
      }
      vault_pilot = {
        group_object_id = run.setup_ephemeral_groups.pilot_group_object_id
        app_role_value  = "23pass-vault-viewers"
      }
    }
    sso_create_verify_my_apps_tile = true
    sso_create_vault_my_apps_tile  = true

    enable_conditional_access  = true
    ca_state                   = "enabledForReportingButNotEnforced"
    ca_included_groups         = [run.setup_ephemeral_groups.pilot_group_object_id]
    ca_excluded_groups         = [run.setup_ephemeral_groups.break_glass_group_object_id]
    ca_included_applications   = ["Office365"]
    ca_sign_in_frequency_hours = 12
  }

  assert {
    condition     = output.entra_eam != null && output.entra_eam.eam_configuration_id != ""
    error_message = "Expected live Entra EAM configuration to be created."
  }

  assert {
    condition     = can(regex("^[0-9a-fA-F-]{36}$", output.entra_eam.entra_tenant_id)) && can(regex("^[0-9a-fA-F-]{36}$", output.entra_eam.entra_app_id))
    error_message = "Expected valid GUIDs for entra_tenant_id and entra_app_id."
  }

  assert {
    condition     = output.entra_sso != null && can(regex("^[0-9a-fA-F-]{36}$", output.entra_sso.client_id))
    error_message = "Expected live Entra SSO Enterprise Application to be created."
  }

  assert {
    condition     = length(output.entra_sso.app_role_ids) == 15
    error_message = "Expected all 15 23Pass/23Verify/23Vault/23AML App Roles on the live Service Principal."
  }

  assert {
    condition     = output.entra_sso.federated_identity_credential_id != null
    error_message = "Expected live Workload Identity Federation credential on the SSO App Registration."
  }

  assert {
    condition     = length(output.entra_sso.my_apps_tile_service_principal_ids) == 2
    error_message = "Expected both 23Verify and 23Vault My Apps tiles to be created."
  }

  assert {
    condition     = output.conditional_access != null && output.conditional_access.policy_id != ""
    error_message = "Expected live Conditional Access policy to be created."
  }

  assert {
    condition     = output.conditional_access.state == "enabledForReportingButNotEnforced"
    error_message = "Expected live Conditional Access policy to remain in report-only mode."
  }
}

run "verify_idempotent_refresh_plan" {
  command = plan

  variables {
    enable_entra_eam             = true
    eam_include_all_users        = false
    eam_include_group_object_ids = [run.setup_ephemeral_groups.pilot_group_object_id]
    eam_exclude_group_object_ids = [run.setup_ephemeral_groups.break_glass_group_object_id]
    eam_grant_admin_consent      = true

    enable_entra_sso              = true
    sso_protocol                  = "oidc"
    sso_workload_identity_subject = "109876543210987654321"
    sso_group_role_assignments = {
      verify_pilot = {
        group_object_id = run.setup_ephemeral_groups.pilot_group_object_id
        app_role_value  = "23pass-verify-admins"
      }
      vault_pilot = {
        group_object_id = run.setup_ephemeral_groups.pilot_group_object_id
        app_role_value  = "23pass-vault-viewers"
      }
    }
    sso_create_verify_my_apps_tile = true
    sso_create_vault_my_apps_tile  = true

    enable_conditional_access  = true
    ca_state                   = "enabledForReportingButNotEnforced"
    ca_included_groups         = [run.setup_ephemeral_groups.pilot_group_object_id]
    ca_excluded_groups         = [run.setup_ephemeral_groups.break_glass_group_object_id]
    ca_included_applications   = ["Office365"]
    ca_sign_in_frequency_hours = 12
  }

  assert {
    condition     = output.entra_eam.eam_configuration_id == run.apply_complete_entra_baseline.entra_eam.eam_configuration_id
    error_message = "EAM configuration ID drifted between apply and idempotency plan."
  }

  assert {
    condition     = output.conditional_access.policy_id == run.apply_complete_entra_baseline.conditional_access.policy_id
    error_message = "Conditional Access policy ID drifted between apply and idempotency plan."
  }
}
