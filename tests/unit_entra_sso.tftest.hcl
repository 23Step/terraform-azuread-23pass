mock_provider "azuread" {
  mock_data "azuread_client_config" {
    defaults = {
      tenant_id = "aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa"
      object_id = "99999999-9999-4999-8999-999999999999"
    }
  }

  mock_resource "azuread_application" {
    defaults = {
      id        = "/applications/77777777-7777-4777-8777-777777777777"
      client_id = "cccccccc-cccc-4ccc-8ccc-cccccccccccc"
      object_id = "77777777-7777-4777-8777-777777777777"
    }
  }

  mock_resource "azuread_service_principal" {
    defaults = {
      object_id = "66666666-6666-4666-8666-666666666666"
      app_role_ids = {
        "23pass-owners"             = "10000000-0000-4000-8000-000000000001"
        "23pass-admins"             = "10000000-0000-4000-8000-000000000002"
        "23pass-developers"         = "10000000-0000-4000-8000-000000000010"
        "23pass-identity-operators" = "10000000-0000-4000-8000-000000000011"
        "23pass-auditors"           = "10000000-0000-4000-8000-000000000012"
        "23pass-sso-admins"         = "10000000-0000-4000-8000-000000000003"
        "23pass-billing-admins"     = "10000000-0000-4000-8000-000000000004"
        "23pass-billing-viewers"    = "10000000-0000-4000-8000-000000000013"
        "23pass-members"            = "10000000-0000-4000-8000-000000000005"
        "23pass-verify-admins"      = "10000000-0000-4000-8000-000000000006"
        "23pass-verify-viewers"     = "10000000-0000-4000-8000-000000000007"
        "23pass-vault-admins"       = "10000000-0000-4000-8000-000000000008"
        "23pass-vault-viewers"      = "10000000-0000-4000-8000-000000000009"
        "23pass-aml-admins"         = "10000000-0000-4000-8000-000000000014"
        "23pass-aml-viewers"        = "10000000-0000-4000-8000-000000000015"
      }
    }
  }

  mock_resource "azuread_application_federated_identity_credential" {
    defaults = {
      id = "fic-mock-1"
    }
  }
}

run "sso_oidc_wif_with_15_roles_zero_graph_perms_and_tiles" {
  command = apply

  module {
    source = "./modules/entra-sso"
  }

  variables {
    org_slug                  = "acme-au"
    protocol                  = "oidc"
    workload_identity_subject = "109876543210987654321"
    group_role_assignments = {
      helpdesk_verify = {
        group_object_id = "11111111-1111-4111-8111-111111111111"
        app_role_value  = "23pass-verify-admins"
      }
      vault_admins = {
        group_object_id = "22222222-2222-4222-8222-222222222222"
        app_role_value  = "23pass-vault-admins"
      }
    }
    create_verify_my_apps_tile = true
    create_vault_my_apps_tile  = true
  }

  assert {
    condition     = length(azuread_application.sso.required_resource_access) == 0
    error_message = "Entra SSO application must request ZERO Microsoft Graph API permissions."
  }

  assert {
    condition     = length(azuread_application.sso.app_role) == 15
    error_message = "Expected all 15 23Pass/23Verify/23Vault/23AML App Roles to be published."
  }

  assert {
    condition     = azuread_service_principal.sso.preferred_single_sign_on_mode == "oidc"
    error_message = "Expected OIDC preferred_single_sign_on_mode."
  }

  assert {
    condition     = length(azuread_application_federated_identity_credential.wif) == 1
    error_message = "Expected Workload Identity Federation credential when workload_identity_subject is set."
  }

  assert {
    condition     = azuread_application_federated_identity_credential.wif[0].issuer == "https://accounts.google.com"
    error_message = "Expected default WIF issuer."
  }

  assert {
    condition     = azuread_application_federated_identity_credential.wif[0].subject == "109876543210987654321"
    error_message = "Expected WIF subject to match workload_identity_subject."
  }

  assert {
    condition     = length(azuread_app_role_assignment.groups) == 2
    error_message = "Expected 2 group App Role assignments."
  }

  assert {
    condition     = length(azuread_application.my_apps_tile) == 2
    error_message = "Expected 2 Entra My Apps launcher tiles (23Verify and 23Vault)."
  }

  assert {
    condition     = output.oidc_issuer_url == "https://login.microsoftonline.com/aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa/v2.0"
    error_message = "Expected Entra v2.0 OIDC issuer URL output."
  }

  assert {
    condition     = output.pass23_sso_endpoints.oidc_redirect_uri == "https://app.23pass.com.au/api/auth/dashboard/sso/oidc/callback"
    error_message = "Expected canonical 23Pass OIDC redirect URI."
  }
}

run "sso_saml_mode_skips_wif_and_configures_saml_acs" {
  command = apply

  module {
    source = "./modules/entra-sso"
  }

  variables {
    org_slug                  = "acme-au"
    protocol                  = "saml"
    workload_identity_subject = "ignored-in-saml-mode"
  }

  assert {
    condition     = length(azuread_application_federated_identity_credential.wif) == 0
    error_message = "SAML mode must not create a Workload Identity Federation credential."
  }

  assert {
    condition     = azuread_service_principal.sso.preferred_single_sign_on_mode == "saml"
    error_message = "Expected SAML preferred_single_sign_on_mode."
  }

  assert {
    condition     = contains(azuread_application.sso.web[0].redirect_uris, "https://app.23pass.com.au/api/auth/dashboard/sso/saml/acs/acme-au")
    error_message = "Expected SAML ACS URL in redirect_uris."
  }

  assert {
    condition     = output.federated_identity_credential_id == null
    error_message = "Expected federated_identity_credential_id to be null in SAML mode."
  }
}

run "sso_rejects_unknown_app_role" {
  command = plan

  module {
    source = "./modules/entra-sso"
  }

  variables {
    org_slug = "acme-au"
    group_role_assignments = {
      bad_role = {
        group_object_id = "11111111-1111-4111-8111-111111111111"
        app_role_value  = "not-a-valid-role"
      }
    }
  }

  expect_failures = [
    var.group_role_assignments,
  ]
}
