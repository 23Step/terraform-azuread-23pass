output "pilot_group_object_id" {
  description = "Object ID of the ephemeral E2E pilot security group."
  value       = azuread_group.pilot.object_id
}

output "break_glass_group_object_id" {
  description = "Object ID of the ephemeral E2E break-glass security group."
  value       = azuread_group.break_glass.object_id
}
