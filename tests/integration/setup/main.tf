resource "azuread_group" "pilot" {
  display_name     = "23Pass E2E Pilot ${var.run_id}"
  description      = "Ephemeral security group created by terraform-azuread-23pass CI E2E tests. Safe to delete."
  security_enabled = true
}

resource "azuread_group" "break_glass" {
  display_name     = "23Pass E2E Break-Glass ${var.run_id}"
  description      = "Ephemeral break-glass security group created by terraform-azuread-23pass CI E2E tests. Safe to delete."
  security_enabled = true
}
