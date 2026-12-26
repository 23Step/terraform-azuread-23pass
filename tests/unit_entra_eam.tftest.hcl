mock_provider "azuread" {
  mock_data "azuread_client_config" {
    defaults = {
      tenant_id = "aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa"
      object_id = "99999999-9999-4999-8999-999999999999"
    }
  }

  mock_data "azuread_service_principal" {
    defaults = {
      object_id = "88888888-8888-4888-8888-888888888888"
    }
  }

  mock_resource "azuread_application" {
    defaults = {
      client_id = "bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb"
      object_id = "77777777-7777-4777-8777-777777777777"
    }
  }

  mock_resource "azuread_service_principal" {
    defaults = {
      object_id = "66666666-6666-4666-8666-666666666666"
    }
  }
}

mock_provider "msgraph" {
  mock_resource "msgraph_resource" {
    defaults = {
      id           = "eam-cfg-mock-1"
      resource_url = "policies/authenticationMethodsPolicy/authenticationMethodConfigurations/eam-cfg-mock-1"
    }
  }
}

run "eam_creates_app_consent_and_v1_policy" {
  command = apply

  module {
    source = "./modules/entra-eam"
  }

  variables {
    pass23_oidc_client_id    = "oidc_live_unit_test"
    display_name             = "23Pass Verified 3FA"
    include_group_object_ids = ["11111111-1111-4111-8111-111111111111"]
    exclude_group_object_ids = ["22222222-2222-4222-8222-222222222222"]
  }

  assert {
    condition     = length(azuread_application.eam) == 1
    error_message = "Expected a dedicated Entra EAM App Registration when existing_entra_app_id is null."
  }

  assert {
    condition     = azuread_application.eam[0].web[0].implicit_grant[0].id_token_issuance_enabled == true
    error_message = "Entra EAM App Registration must enable ID token issuance."
  }

  assert {
    condition     = contains(azuread_application.eam[0].web[0].redirect_uris, "https://auth.23pass.com/oidc/authorize")
    error_message = "Entra EAM App Registration must register the 23Pass authorize endpoint as a redirect URI."
  }

  assert {
    condition     = length(azuread_service_principal_delegated_permission_grant.eam_consent) == 1
    error_message = "Expected automated admin consent grant when grant_admin_consent = true."
  }

  assert {
    condition     = msgraph_resource.entra_eam.url == "policies/authenticationMethodsPolicy/authenticationMethodConfigurations"
    error_message = "Expected Graph authenticationMethodConfigurations URL."
  }

  assert {
    condition     = msgraph_resource.entra_eam.api_version == "v1.0"
    error_message = "Entra EAM must target Microsoft Graph v1.0."
  }

  assert {
    condition     = msgraph_resource.entra_eam.body["@odata.type"] == "#microsoft.graph.externalAuthenticationMethodConfiguration"
    error_message = "Expected externalAuthenticationMethodConfiguration @odata.type."
  }

  assert {
    condition     = msgraph_resource.entra_eam.body.openIdConnectSetting.clientId == "oidc_live_unit_test"
    error_message = "Expected openIdConnectSetting.clientId to match pass23_oidc_client_id."
  }

  assert {
    condition     = msgraph_resource.entra_eam.body.openIdConnectSetting.discoveryUrl == "https://auth.23pass.com/.well-known/openid-configuration"
    error_message = "Expected default 23Pass discoveryUrl."
  }

  assert {
    condition     = msgraph_resource.entra_eam.body.includeTargets[0].id == "11111111-1111-4111-8111-111111111111"
    error_message = "Expected pilot group in includeTargets."
  }

  assert {
    condition     = msgraph_resource.entra_eam.body.excludeTargets[0].id == "22222222-2222-4222-8222-222222222222"
    error_message = "Expected break-glass group in excludeTargets."
  }

  assert {
    condition     = output.entra_tenant_id == "aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa"
    error_message = "Expected entra_tenant_id output to propagate current tenant."
  }

  assert {
    condition     = output.pass23_pinning_summary.expected_redirect_uri == "https://login.microsoftonline.com/common/federation/externalauthprovider"
    error_message = "Expected Entra EAM callback URI in pass23_pinning_summary."
  }
}

run "eam_reuses_existing_app_and_targets_all_users" {
  command = apply

  module {
    source = "./modules/entra-eam"
  }

  variables {
    pass23_oidc_client_id = "oidc_live_existing_app"
    existing_entra_app_id = "33333333-3333-4333-8333-333333333333"
    grant_admin_consent   = false
    include_all_users     = true
  }

  assert {
    condition     = length(azuread_application.eam) == 0
    error_message = "Must not create a new App Registration when existing_entra_app_id is provided."
  }

  assert {
    condition     = azuread_service_principal.eam.use_existing == true
    error_message = "Service principal must set use_existing = true when reusing an existing app."
  }

  assert {
    condition     = length(azuread_service_principal_delegated_permission_grant.eam_consent) == 0
    error_message = "Must not create delegated permission grant when grant_admin_consent = false."
  }

  assert {
    condition     = msgraph_resource.entra_eam.body.includeTargets[0].id == "all_users"
    error_message = "Expected includeTargets to target all_users."
  }

  assert {
    condition     = output.entra_app_id == "33333333-3333-4333-8333-333333333333"
    error_message = "Expected entra_app_id output to match existing_entra_app_id."
  }
}

run "eam_rejects_empty_targets" {
  command = plan

  module {
    source = "./modules/entra-eam"
  }

  variables {
    pass23_oidc_client_id    = "oidc_live_empty_targets"
    include_all_users        = false
    include_group_object_ids = []
  }

  expect_failures = [
    msgraph_resource.entra_eam,
  ]
}

run "eam_rejects_invalid_discovery_url" {
  command = plan

  module {
    source = "./modules/entra-eam"
  }

  variables {
    pass23_oidc_client_id = "oidc_live_bad_url"
    discovery_url         = "http://insecure.example.com/oidc"
    include_all_users     = true
  }

  expect_failures = [
    var.discovery_url,
  ]
}
