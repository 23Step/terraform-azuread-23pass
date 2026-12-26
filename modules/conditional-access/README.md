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

## Reference

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.6.0 |
| <a name="requirement_azuread"></a> [azuread](#requirement\_azuread) | >= 3.0.0, < 4.0.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_azuread"></a> [azuread](#provider\_azuread) | >= 3.0.0, < 4.0.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [azuread_conditional_access_policy.require_mfa](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/conditional_access_policy) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_allow_no_break_glass_exclusion"></a> [allow\_no\_break\_glass\_exclusion](#input\_allow\_no\_break\_glass\_exclusion) | Safety override. By default, setting state = "enabled" without at least one entry in excluded\_users or excluded\_groups fails validation to prevent tenant lockout. | `bool` | `false` | no |
| <a name="input_client_app_types"></a> [client\_app\_types](#input\_client\_app\_types) | Client app types targeted by the policy. | `list(string)` | <pre>[<br/>  "browser",<br/>  "mobileAppsAndDesktopClients"<br/>]</pre> | no |
| <a name="input_display_name"></a> [display\_name](#input\_display\_name) | Display name of the Microsoft Entra Conditional Access policy. | `string` | `"23Pass - Require Verified MFA (Entra EAM)"` | no |
| <a name="input_excluded_applications"></a> [excluded\_applications](#input\_excluded\_applications) | Optional cloud application IDs excluded from the policy. | `list(string)` | `[]` | no |
| <a name="input_excluded_groups"></a> [excluded\_groups](#input\_excluded\_groups) | Break-glass / emergency access security group Object IDs excluded from the policy. | `list(string)` | `[]` | no |
| <a name="input_excluded_roles"></a> [excluded\_roles](#input\_excluded\_roles) | Optional Entra directory role template IDs excluded from the policy. | `list(string)` | `[]` | no |
| <a name="input_excluded_users"></a> [excluded\_users](#input\_excluded\_users) | Break-glass / emergency access user Object IDs excluded from the policy. | `list(string)` | `[]` | no |
| <a name="input_included_applications"></a> [included\_applications](#input\_included\_applications) | Target cloud applications. Defaults to ["Office365"]; set to ["All"] or specific app IDs (for example, Microsoft Admin Portals or 23Pass Enterprise App ID). | `list(string)` | <pre>[<br/>  "Office365"<br/>]</pre> | no |
| <a name="input_included_groups"></a> [included\_groups](#input\_included\_groups) | Security group Object IDs included in the policy (recommended for phased pilot rollouts). | `list(string)` | `[]` | no |
| <a name="input_included_roles"></a> [included\_roles](#input\_included\_roles) | Entra directory role template IDs included in the policy (for example, Global Administrator "62e90394-69f5-4237-9190-012177145e10"). | `list(string)` | `[]` | no |
| <a name="input_included_users"></a> [included\_users](#input\_included\_users) | User Object IDs or "All" / "GuestsOrExternalUsers" included in the policy. Leave empty when scoping by included\_groups or included\_roles. | `list(string)` | `[]` | no |
| <a name="input_sign_in_frequency_hours"></a> [sign\_in\_frequency\_hours](#input\_sign\_in\_frequency\_hours) | Optional re-authentication sign-in frequency in hours (1 to 240). Recommended for privileged admin or M365 high-risk policies. | `number` | `null` | no |
| <a name="input_state"></a> [state](#input\_state) | Policy enforcement state. Defaults to report-only ("enabledForReportingButNotEnforced") for safe MSP rollout. Allowed: "enabledForReportingButNotEnforced", "enabled", "disabled". | `string` | `"enabledForReportingButNotEnforced"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_display_name"></a> [display\_name](#output\_display\_name) | Display name of the Conditional Access policy. |
| <a name="output_policy_id"></a> [policy\_id](#output\_policy\_id) | Microsoft Entra ID Conditional Access policy ID. |
| <a name="output_state"></a> [state](#output\_state) | Configured state of the Conditional Access policy. |
<!-- END_TF_DOCS -->
