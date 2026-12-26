output "policy_id" {
  description = "Microsoft Entra ID Conditional Access policy ID."
  value       = azuread_conditional_access_policy.require_mfa.id
}

output "display_name" {
  description = "Display name of the Conditional Access policy."
  value       = azuread_conditional_access_policy.require_mfa.display_name
}

output "state" {
  description = "Configured state of the Conditional Access policy."
  value       = azuread_conditional_access_policy.require_mfa.state
}
