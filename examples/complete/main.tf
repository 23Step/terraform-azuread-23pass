module "pass23_entra" {
  source = "../.."

  # 1. Microsoft Entra ID External Authentication Method (23Pass 3FA / 4FA)
  enable_entra_eam             = true
  eam_pass23_oidc_client_id    = var.pass23_oidc_client_id
  eam_display_name             = "23Pass Verified 3FA"
  eam_include_group_object_ids = [var.pilot_group_object_id]
  eam_exclude_group_object_ids = [var.break_glass_group_object_id]

  # 2. Secretless Enterprise SSO (OIDC WIF) + 23Verify/23Vault App Roles + My Apps Tiles
  enable_entra_sso              = true
  sso_org_slug                  = var.pass23_org_slug
  sso_protocol                  = "oidc"
  sso_workload_identity_subject = var.pass23_wif_subject
  sso_group_role_assignments = {
    helpdesk_verify = {
      group_object_id = var.helpdesk_group_object_id
      app_role_value  = "23pass-verify-admins"
    }
    vault_admins = {
      group_object_id = var.vault_admins_group_object_id
      app_role_value  = "23pass-vault-admins"
    }
  }
  sso_create_verify_my_apps_tile = true
  sso_create_vault_my_apps_tile  = true

  # 3. Break-Glass-Safe Conditional Access Policy (starts in Report-Only mode)
  enable_conditional_access  = true
  ca_display_name            = "23Pass - Require Verified MFA for Office 365"
  ca_state                   = "enabledForReportingButNotEnforced"
  ca_included_groups         = [var.pilot_group_object_id]
  ca_excluded_groups         = [var.break_glass_group_object_id]
  ca_included_applications   = ["Office365"]
  ca_sign_in_frequency_hours = 12
}
