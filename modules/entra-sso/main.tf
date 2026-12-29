locals {
  effective_display_name = coalesce(var.display_name, "23Pass (${var.org_slug})")
  oidc_redirect_uri      = "${var.pass23_app_origin}/api/auth/dashboard/sso/oidc/callback"
  oidc_initiate_uri      = "${var.pass23_app_origin}/api/auth/dashboard/sso/oidc/start?org=${var.org_slug}"
  logout_url             = "${var.pass23_app_origin}/admin"
  direct_sso_url         = "${var.pass23_app_origin}/admin?org=${var.org_slug}"
  saml_entity_id         = "${var.pass23_app_origin}/api/auth/dashboard/sso/saml/metadata/${var.org_slug}"
  saml_acs_url           = "${var.pass23_app_origin}/api/auth/dashboard/sso/saml/acs/${var.org_slug}"
  saml_start_url         = "${var.pass23_app_origin}/api/auth/dashboard/sso/saml/start?org=${var.org_slug}"
  scim_base_url          = "${var.pass23_app_origin}/api/scim/v2"

  # Complete 15 canonical 23Pass RBAC v2 App Roles (23Pass, 23Verify, 23Vault, 23AML)
  # emitted in Entra `roles` claims without requesting any Microsoft Graph API permissions.
  app_roles = {
    owner = {
      display_name = "23Pass Owners"
      description  = "Full 23Pass, 23Verify, and 23Vault organisation owner access."
      value        = "23pass-owners"
    }
    admin = {
      display_name = "23Pass Admins"
      description  = "Full 23Pass product and team operations administrator access."
      value        = "23pass-admins"
    }
    developer = {
      display_name = "23Pass Developers"
      description  = "Configure projects, Site Guard routes, SDK/API keys, Identity, Login/OIDC, and Identity Lab."
      value        = "23pass-developers"
    }
    identity_operator = {
      display_name = "23Pass Identity Operators"
      description  = "Operate 23Pass Identity KYC verification sessions and webhook replays without secret key access."
      value        = "23pass-identity-operators"
    }
    auditor = {
      display_name = "23Pass Auditors"
      description  = "Read-only compliance access to Audit Logs, Cyber Insurance packs, Monitor PDFs, and team roster."
      value        = "23pass-auditors"
    }
    sso_admin = {
      display_name = "23Pass SSO Admins"
      description  = "Manage Enterprise SSO rollout, SAML certs, workspace login policy, OIDC apps, and non-privileged group mappings."
      value        = "23pass-sso-admins"
    }
    billing_admin = {
      display_name = "23Pass Billing Admins"
      description  = "Manage subscriptions, payment methods, GST invoices, and ecosystem add-on tiers."
      value        = "23pass-billing-admins"
    }
    billing_viewer = {
      display_name = "23Pass Billing Viewers"
      description  = "Read-only visibility into subscriptions, monthly usage, GST cost estimates, and Partner Fleet billing."
      value        = "23pass-billing-viewers"
    }
    member = {
      display_name = "23Pass Members"
      description  = "Standard read-only 23Pass workspace member access (secret keys and PII redacted)."
      value        = "23pass-members"
    }
    verify_admin = {
      display_name = "23Verify Admins"
      description  = "Administer 23Verify helpdesk caller verification and identity checks."
      value        = "23pass-verify-admins"
    }
    verify_viewer = {
      display_name = "23Verify Viewers"
      description  = "Read-only auditor access to 23Verify verification logs and reports."
      value        = "23pass-verify-viewers"
    }
    vault_admin = {
      display_name = "23Vault Admins"
      description  = "Administer 23Vault zero-knowledge document rooms and access policies."
      value        = "23pass-vault-admins"
    }
    vault_viewer = {
      display_name = "23Vault Viewers"
      description  = "Read-only access to authorised 23Vault document rooms."
      value        = "23pass-vault-viewers"
    }
    aml_admin = {
      display_name = "23AML Admins"
      description  = "Administer 23AML compliance checks, DVS workflows, and AUSTRAC reporting."
      value        = "23pass-aml-admins"
    }
    aml_viewer = {
      display_name = "23AML Viewers"
      description  = "Read-only auditor access to 23AML compliance cases and reports."
      value        = "23pass-aml-viewers"
    }
  }

  my_apps_tiles = merge(
    var.create_verify_my_apps_tile ? {
      verify = {
        display_name = var.verify_tile_display_name
        url          = var.verify_app_url
        description  = "23Verify caller and identity verification portal (SSO via 23Pass)."
      }
    } : {},
    var.create_vault_my_apps_tile ? {
      vault = {
        display_name = var.vault_tile_display_name
        url          = var.vault_app_url
        description  = "23Vault encrypted document vault portal (SSO via 23Pass)."
      }
    } : {},
  )
}

data "azuread_client_config" "current" {}

# Single-tenant Microsoft Entra application with ZERO Microsoft Graph API permissions (Microsoft SFI aligned).
resource "azuread_application" "sso" {
  display_name            = local.effective_display_name
  sign_in_audience        = "AzureADMyOrg"
  group_membership_claims = var.group_membership_claims
  identifier_uris         = var.protocol == "saml" ? var.saml_identifier_uris : []
  owners                  = length(var.owners) > 0 ? var.owners : null

  feature_tags {
    enterprise            = true
    custom_single_sign_on = var.protocol == "saml"
    hide                  = var.hide_from_my_apps
  }

  web {
    homepage_url  = var.protocol == "oidc" ? local.oidc_initiate_uri : local.saml_start_url
    redirect_uris = var.protocol == "oidc" ? [local.oidc_redirect_uri] : [local.saml_acs_url]
    logout_url    = local.logout_url
  }

  dynamic "app_role" {
    for_each = local.app_roles
    content {
      allowed_member_types = ["User"]
      description          = app_role.value.description
      display_name         = app_role.value.display_name
      enabled              = true
      id                   = uuidv5("url", "https://23pass.com/entra/app-roles/${var.org_slug}/${app_role.value.value}")
      value                = app_role.value.value
    }
  }
}

resource "azuread_service_principal" "sso" {
  client_id                     = azuread_application.sso.client_id
  app_role_assignment_required  = var.app_role_assignment_required
  preferred_single_sign_on_mode = var.protocol == "saml" ? "saml" : "oidc"
  login_url                     = var.protocol == "oidc" ? local.oidc_initiate_uri : local.saml_start_url
  owners                        = length(var.owners) > 0 ? var.owners : null

  feature_tags {
    enterprise            = true
    custom_single_sign_on = var.protocol == "saml"
    hide                  = var.hide_from_my_apps
  }
}

# Recommended (Zero Static Secrets): Workload Identity Federation credential for OIDC SSO.
resource "azuread_application_federated_identity_credential" "wif" {
  count = var.protocol == "oidc" && var.workload_identity_subject != null ? 1 : 0

  application_id = azuread_application.sso.id
  display_name   = "23Pass-WIF-OIDC"
  description    = "Keyless OIDC client authentication from 23Pass runtime."
  audiences      = [var.wif_audience]
  issuer         = var.wif_issuer
  subject        = var.workload_identity_subject
}

# Optional Entra security group -> 23Pass / 23Verify / 23Vault App Role assignments.
resource "azuread_app_role_assignment" "groups" {
  for_each = var.group_role_assignments

  app_role_id         = azuread_service_principal.sso.app_role_ids[each.value.app_role_value]
  principal_object_id = each.value.group_object_id
  resource_object_id  = azuread_service_principal.sso.object_id
}

# Optional Microsoft 365 App Launcher / Entra My Apps linked launcher tiles for 23Verify & 23Vault.
resource "azuread_application" "my_apps_tile" {
  for_each = local.my_apps_tiles

  display_name     = each.value.display_name
  description      = each.value.description
  sign_in_audience = "AzureADMyOrg"
  owners           = length(var.owners) > 0 ? var.owners : null

  feature_tags {
    enterprise = true
    hide       = false
  }

  web {
    homepage_url = each.value.url
  }
}

resource "azuread_service_principal" "my_apps_tile" {
  for_each = local.my_apps_tiles

  client_id                     = azuread_application.my_apps_tile[each.key].client_id
  app_role_assignment_required  = false
  preferred_single_sign_on_mode = "notSupported"
  login_url                     = each.value.url
  description                   = each.value.description
  owners                        = length(var.owners) > 0 ? var.owners : null

  feature_tags {
    enterprise = true
    hide       = false
  }
}
