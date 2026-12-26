# Break-Glass-Safe Conditional Access Policy for 23Pass External MFA

Provisions a Microsoft Entra Conditional Access policy (`azuread_conditional_access_policy`) designed for MSP and enterprise rollouts of **23Pass External Authentication Methods (EAM)**.

## Built-In Safety Guardrails

1. **Report-Only Default**: `state` defaults to `"enabledForReportingButNotEnforced"` so MSPs can validate sign-in impact before enforcement.
2. **Mandatory Break-Glass Exclusion**: Setting `state = "enabled"` without at least one entry in `excluded_users` or `excluded_groups` fails Terraform precondition validation (unless explicitly overridden via `allow_no_break_glass_exclusion = true`).
3. **EAM-Compatible MFA Grant Control**: Uses `built_in_controls = ["mfa"]` (**Require multifactor authentication**). Do **not** replace this with built-in Entra Authentication Strength policies until Microsoft supports External MFA in Authentication Strength.

## Licensing & Permissions

- **License**: Microsoft Entra ID P1 or P2 (included in Microsoft 365 Business Premium, E3/E5).
- **Permissions**: `Policy.ReadWrite.ConditionalAccess` and `Policy.Read.All` (or Conditional Access Administrator role).

## Usage

```hcl
module "conditional_access_m365" {
  source  = "23Step/23pass/azuread//modules/conditional-access"
  version = "~> 1.0"

  display_name            = "23Pass - Require Verified MFA for Office 365"
  state                   = "enabledForReportingButNotEnforced"
  included_groups         = [var.pilot_group_object_id]
  excluded_groups         = [var.break_glass_group_object_id]
  included_applications   = ["Office365"]
  sign_in_frequency_hours = 12
}
```
