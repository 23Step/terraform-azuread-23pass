output "entra_tenant_id" {
  description = "Microsoft Entra Tenant ID (GUID)."
  value       = data.azuread_client_config.current.tenant_id
}

output "application_id" {
  description = "Terraform resource ID of the created Entra Application (/applications/<object_id>)."
  value       = azuread_application.sso.id
}

output "application_object_id" {
  description = "Object ID of the created Entra Application."
  value       = azuread_application.sso.object_id
}

output "client_id" {
  description = "Application (client) ID to paste into 23Pass Dashboard -> Enterprise SSO."
  value       = azuread_application.sso.client_id
}

output "service_principal_object_id" {
  description = "Object ID of the created Entra Enterprise Application (Service Principal)."
  value       = azuread_service_principal.sso.object_id
}

output "oidc_issuer_url" {
  description = "Microsoft Entra v2.0 OIDC Issuer URL to configure in 23Pass Enterprise SSO."
  value       = "https://login.microsoftonline.com/${data.azuread_client_config.current.tenant_id}/v2.0"
}

output "app_role_ids" {
  description = "Map of 23Pass, 23Verify, and 23Vault App Role values to their Entra GUIDs."
  value       = azuread_service_principal.sso.app_role_ids
}

output "federated_identity_credential_id" {
  description = "ID of the secretless Workload Identity Federation credential, if created."
  value       = try(azuread_application_federated_identity_credential.wif[0].id, null)
}

output "my_apps_tile_service_principal_ids" {
  description = "Map of optional 23Verify / 23Vault Entra My Apps tile keys to their Service Principal Object IDs."
  value       = { for k, sp in azuread_service_principal.my_apps_tile : k => sp.object_id }
}

output "pass23_sso_endpoints" {
  description = "23Pass SSO and SCIM 2.0 endpoints configured for this organisation."
  value = {
    protocol          = var.protocol
    direct_sso_url    = local.direct_sso_url
    oidc_redirect_uri = local.oidc_redirect_uri
    oidc_initiate_uri = local.oidc_initiate_uri
    saml_entity_id    = local.saml_entity_id
    saml_acs_url      = local.saml_acs_url
    saml_metadata_url = local.saml_entity_id
    saml_start_url    = local.saml_start_url
    scim_base_url     = local.scim_base_url
  }
}
