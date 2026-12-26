module "entra_eam" {
  source = "./modules/entra-eam"
  count  = var.enable_entra_eam ? 1 : 0

  pass23_oidc_client_id      = var.eam_pass23_oidc_client_id
  display_name               = var.eam_display_name
  state                      = var.eam_state
  discovery_url              = var.eam_discovery_url
  pass23_authorize_endpoint  = var.eam_pass23_authorize_endpoint
  existing_entra_app_id      = var.eam_existing_entra_app_id
  entra_app_display_name     = var.eam_entra_app_display_name
  entra_app_sign_in_audience = var.eam_entra_app_sign_in_audience
  grant_admin_consent        = var.eam_grant_admin_consent
  include_all_users          = var.eam_include_all_users
  include_group_object_ids   = var.eam_include_group_object_ids
  exclude_group_object_ids   = var.eam_exclude_group_object_ids
  owners                     = var.owners
}

module "entra_sso" {
  source = "./modules/entra-sso"
  count  = var.enable_entra_sso ? 1 : 0

  org_slug                     = var.sso_org_slug
  display_name                 = var.sso_display_name
  protocol                     = var.sso_protocol
  pass23_app_origin            = var.sso_pass23_app_origin
  workload_identity_subject    = var.sso_workload_identity_subject
  app_role_assignment_required = var.sso_app_role_assignment_required
  group_role_assignments       = var.sso_group_role_assignments
  create_verify_my_apps_tile   = var.sso_create_verify_my_apps_tile
  verify_app_url               = var.sso_verify_app_url
  create_vault_my_apps_tile    = var.sso_create_vault_my_apps_tile
  vault_app_url                = var.sso_vault_app_url
  owners                       = var.owners
}

module "conditional_access" {
  source = "./modules/conditional-access"
  count  = var.enable_conditional_access ? 1 : 0

  display_name                   = var.ca_display_name
  state                          = var.ca_state
  included_users                 = var.ca_included_users
  included_groups                = var.ca_included_groups
  included_roles                 = var.ca_included_roles
  excluded_users                 = var.ca_excluded_users
  excluded_groups                = var.ca_excluded_groups
  allow_no_break_glass_exclusion = var.ca_allow_no_break_glass_exclusion
  included_applications          = var.ca_included_applications
  excluded_applications          = var.ca_excluded_applications
  sign_in_frequency_hours        = var.ca_sign_in_frequency_hours
}
