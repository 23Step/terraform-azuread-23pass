output "entra_eam_pinning" {
  description = "Copy entra_tenant_id and entra_app_id into your 23Pass OIDC 3FA Provider client."
  value       = module.pass23_entra.entra_eam
}

output "entra_sso" {
  description = "Client ID, OIDC Issuer URL, App Role GUIDs, and My Apps tile IDs."
  value       = module.pass23_entra.entra_sso
}

output "conditional_access" {
  description = "Created Conditional Access policy ID and enforcement state."
  value       = module.pass23_entra.conditional_access
}
