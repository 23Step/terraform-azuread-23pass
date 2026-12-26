locals {
  msgraph_app_id         = "00000003-0000-0000-c000-000000000000"
  msgraph_openid_scope   = "37f7f235-527c-4136-accd-4a02d197296e"
  msgraph_profile_scope  = "14dad69e-099b-42c9-810b-d002981feec1"
  create_entra_app       = var.existing_entra_app_id == null
  entra_app_id           = local.create_entra_app ? azuread_application.eam[0].client_id : var.existing_entra_app_id
  entra_eam_callback_uri = "https://login.microsoftonline.com/common/federation/externalauthprovider"

  include_targets = var.include_all_users ? [
    {
      id                     = "all_users"
      targetType             = "group"
      isRegistrationRequired = false
    }
    ] : [
    for group_id in var.include_group_object_ids : {
      id                     = group_id
      targetType             = "group"
      isRegistrationRequired = false
    }
  ]

  exclude_targets = [
    for group_id in var.exclude_group_object_ids : {
      id         = group_id
      targetType = "group"
    }
  ]
}

data "azuread_client_config" "current" {}

resource "azuread_application" "eam" {
  count = local.create_entra_app ? 1 : 0

  display_name     = var.entra_app_display_name
  sign_in_audience = var.entra_app_sign_in_audience
  owners           = length(var.owners) > 0 ? var.owners : null

  web {
    redirect_uris = [var.pass23_authorize_endpoint]

    implicit_grant {
      id_token_issuance_enabled = true
    }
  }

  # Least-privilege OIDC scopes only (openid, profile) for Entra EAM id_token_hint validation.
  required_resource_access {
    resource_app_id = local.msgraph_app_id

    resource_access {
      id   = local.msgraph_openid_scope
      type = "Scope"
    }

    resource_access {
      id   = local.msgraph_profile_scope
      type = "Scope"
    }
  }
}

resource "azuread_service_principal" "eam" {
  client_id    = local.entra_app_id
  use_existing = !local.create_entra_app
  owners       = length(var.owners) > 0 ? var.owners : null

  feature_tags {
    enterprise = true
    hide       = true
  }
}

data "azuread_service_principal" "msgraph" {
  count     = var.grant_admin_consent ? 1 : 0
  client_id = local.msgraph_app_id
}

resource "azuread_service_principal_delegated_permission_grant" "eam_consent" {
  count = var.grant_admin_consent ? 1 : 0

  service_principal_object_id          = azuread_service_principal.eam.object_id
  resource_service_principal_object_id = data.azuread_service_principal.msgraph[0].object_id
  claim_values                         = ["openid", "profile"]
}

resource "msgraph_resource" "entra_eam" {
  url                     = "policies/authenticationMethodsPolicy/authenticationMethodConfigurations"
  api_version             = "v1.0"
  ignore_missing_property = true

  body = {
    "@odata.type" = "#microsoft.graph.externalAuthenticationMethodConfiguration"
    displayName   = var.display_name
    state         = var.state
    appId         = local.entra_app_id
    openIdConnectSetting = {
      clientId     = var.pass23_oidc_client_id
      discoveryUrl = var.discovery_url
    }
    includeTargets = local.include_targets
    excludeTargets = local.exclude_targets
  }

  response_export_values = {
    id           = "id"
    display_name = "displayName"
    state        = "state"
    app_id       = "appId"
  }

  depends_on = [
    azuread_service_principal.eam,
    azuread_service_principal_delegated_permission_grant.eam_consent,
  ]

  lifecycle {
    precondition {
      condition     = var.include_all_users || length(var.include_group_object_ids) > 0
      error_message = "Set include_all_users = true or provide at least one group Object ID in include_group_object_ids."
    }
  }
}
