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
      id        = "/applications/77777777-7777-4777-8777-777777777777"
      client_id = "bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb"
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
}

mock_provider "msgraph" {
  mock_resource "msgraph_resource" {
    defaults = {
      id           = "eam-cfg-root-1"
      resource_url = "policies/authenticationMethodsPolicy/authenticationMethodConfigurations/eam-cfg-root-1"
    }
  }
}

run "root_all_submodules_enabled" {
  command = apply

  variables {
    enable_entra_eam             = true
    eam_pass23_oidc_client_id    = "oidc_live_root_test"
    eam_include_group_object_ids = ["11111111-1111-4111-8111-111111111111"]
    eam_exclude_group_object_ids = ["22222222-2222-4222-8222-222222222222"]

    enable_entra_sso              = true
    sso_org_slug                  = "acme-au"
    sso_protocol                  = "oidc"
    sso_workload_identity_subject = "109876543210987654321"
    sso_group_role_assignments = {
      verify = {
        group_object_id = "11111111-1111-4111-8111-111111111111"
        app_role_value  = "23pass-verify-admins"
      }
    }
    sso_create_verify_my_apps_tile = true
    sso_create_vault_my_apps_tile  = true

    enable_conditional_access = true
    ca_included_groups        = ["11111111-1111-4111-8111-111111111111"]
    ca_excluded_groups        = ["22222222-2222-4222-8222-222222222222"]
  }

  assert {
    condition     = output.entra_eam != null
    error_message = "Expected entra_eam output when enable_entra_eam = true."
  }

  assert {
    condition     = output.entra_sso != null
    error_message = "Expected entra_sso output when enable_entra_sso = true."
  }

  assert {
    condition     = output.conditional_access != null
    error_message = "Expected conditional_access output when enable_conditional_access = true."
  }

  assert {
    condition     = length(output.entra_sso.my_apps_tile_service_principal_ids) == 2
    error_message = "Expected both Verify and Vault My Apps tile IDs in root output."
  }
}

run "root_eam_only_leaves_sso_and_ca_null" {
  command = apply

  variables {
    enable_entra_eam          = true
    eam_pass23_oidc_client_id = "oidc_live_eam_only"
    eam_include_all_users     = true
    enable_entra_sso          = false
    enable_conditional_access = false
  }

  assert {
    condition     = output.entra_eam != null
    error_message = "Expected entra_eam output."
  }

  assert {
    condition     = output.entra_sso == null
    error_message = "Expected entra_sso output to be null when disabled."
  }

  assert {
    condition     = output.conditional_access == null
    error_message = "Expected conditional_access output to be null when disabled."
  }
}

run "root_all_disabled_outputs_null" {
  command = apply

  variables {
    enable_entra_eam          = false
    enable_entra_sso          = false
    enable_conditional_access = false
  }

  assert {
    condition     = output.entra_eam == null && output.entra_sso == null && output.conditional_access == null
    error_message = "Expected all submodule outputs to be null when all toggles are false."
  }
}
