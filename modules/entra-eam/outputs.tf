output "eam_configuration_id" {
  description = "Microsoft Graph ID of the externalAuthenticationMethodConfiguration policy resource."
  value       = msgraph_resource.entra_eam.id
}

output "eam_resource_url" {
  description = "Microsoft Graph relative URL of the created External Authentication Method configuration."
  value       = msgraph_resource.entra_eam.resource_url
}

output "entra_tenant_id" {
  description = "Microsoft Entra Tenant ID (GUID) to pin on the 23Pass OIDC 3FA client (entra_tenant_id)."
  value       = data.azuread_client_config.current.tenant_id
}

output "entra_app_id" {
  description = "Microsoft Entra Application (client) ID (GUID) to pin on the 23Pass OIDC 3FA client (entra_app_id)."
  value       = local.entra_app_id
}

output "service_principal_object_id" {
  description = "Object ID of the Microsoft Entra Service Principal associated with the EAM app."
  value       = azuread_service_principal.eam.object_id
}

output "pass23_pinning_summary" {
  description = "Values to configure on your 23Pass OIDC 3FA Provider client (Microsoft Entra ID preset) for cryptographic id_token_hint pinning and 1-to-1 user binding."
  value = {
    entra_tenant_id         = data.azuread_client_config.current.tenant_id
    entra_app_id            = local.entra_app_id
    pass23_oidc_client_id   = var.pass23_oidc_client_id
    discovery_url           = var.discovery_url
    expected_redirect_uri   = local.entra_eam_callback_uri
    eam_configuration_id    = msgraph_resource.entra_eam.id
    admin_consent_automated = var.grant_admin_consent
  }
}
