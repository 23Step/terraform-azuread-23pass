# Terraform & OpenTofu Module: Microsoft Entra ID (Azure AD) for 23Pass, 23Verify & 23Vault

[![CI](https://github.com/23Step/terraform-azuread-23pass/actions/workflows/ci.yml/badge.svg)](https://github.com/23Step/terraform-azuread-23pass/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Official **Terraform** and **OpenTofu** module for integrating **Microsoft Entra ID** (formerly Azure AD) with the **23Step** identity & trust suite — **23Pass**, **23Verify**, and **23Vault**.

> **Why `terraform-azuread-23pass`?** HashiCorp's Terraform Registry and the OpenTofu Registry map repositories named `terraform-<PROVIDER>-<NAME>` to the official `hashicorp/azuread` provider namespace (`source = "23Step/23pass/azuread"`). All resources target **Microsoft Entra ID** via `hashicorp/azuread` (`v3.x`) and `microsoft/msgraph` (`v1.0`).

For MSPs using **PowerShell / GDAP / CIPP** without Terraform, see our companion toolkit: **[`23Step/23pass-m365`](https://github.com/23Step/23pass-m365)**. For deploying zero-code **Site Guard (Route Guard)** on Azure Container Apps, see **[`23Step/terraform-azurerm-23pass`](https://github.com/23Step/terraform-azurerm-23pass)**.

## Submodules

| Module | Registry Source | What It Provisions |
| --- | --- | --- |
| **Root (all-in-one)** | `23Step/23pass/azuread` | Composes EAM, SSO, and Conditional Access behind feature toggles |
| **Entra EAM (3FA/4FA)** | `23Step/23pass/azuread//modules/entra-eam` | Entra EAM App Registration, Service Principal, optional admin consent, and Graph v1.0 `externalAuthenticationMethodConfiguration` |
| **Entra SSO & My Apps** | `23Step/23pass/azuread//modules/entra-sso` | Zero-Graph-permission single-tenant Enterprise App (OIDC Workload Identity Federation or SAML 2.0), all **15 App Roles** (`23Pass`, `23Verify`, `23Vault`, `23AML`), group role assignments, and optional **M365 / Entra My Apps** launcher tiles |
| **Conditional Access** | `23Step/23pass/azuread//modules/conditional-access` | Break-glass-safe Conditional Access MFA policy (defaults to **Report-Only** and blocks enforcement without break-glass exclusions) |

## Quick Start

### 1. Entra External Authentication Method (23Pass 3FA/4FA)

```hcl
module "entra_eam" {
  source  = "23Step/23pass/azuread//modules/entra-eam"
  version = "~> 1.0"

  pass23_oidc_client_id    = var.pass23_oidc_client_id
  display_name             = "23Pass Verified 3FA"
  include_group_object_ids = [var.pilot_group_object_id]
  exclude_group_object_ids = [var.break_glass_group_object_id]
}
```

After applying, copy `module.entra_eam.entra_tenant_id` and `module.entra_eam.entra_app_id` into your 23Pass Dashboard (**OIDC 3FA Provider -> Microsoft Entra ID client**) to enable cryptographic `id_token_hint` pinning and 1-to-1 Entra-to-23Pass user binding.

### 2. Secretless Enterprise SSO (23Pass, 23Verify & 23Vault) + My Apps Tiles

```hcl
module "entra_sso" {
  source  = "23Step/23pass/azuread//modules/entra-sso"
  version = "~> 1.0"

  org_slug                  = "acme-au"
  protocol                  = "oidc"
  workload_identity_subject = var.pass23_wif_subject

  group_role_assignments = {
    helpdesk_verify = {
      group_object_id = var.helpdesk_group_object_id
      app_role_value  = "23pass-verify-admins"
    }
    finance_vault = {
      group_object_id = var.finance_group_object_id
      app_role_value  = "23pass-vault-admins"
    }
  }

  create_verify_my_apps_tile = true
  create_vault_my_apps_tile  = true
}
```

### 3. Break-Glass-Safe Conditional Access Policy

```hcl
module "conditional_access" {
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

> **Entra EAM & Conditional Access Note:** Always enforce Entra EAM using **Grant -> Require multifactor authentication** (`built_in_controls = ["mfa"]`), not Entra built-in Authentication Strength policies, as Microsoft's built-in Authentication Strength grant controls do not satisfy External Authentication Methods.

## Published App Roles (`modules/entra-sso`)

| App Role Value | Product Scope | Description |
| --- | --- | --- |
| `23pass-owners` | 23Pass + 23Verify + 23Vault | Full organisation owner access across linked workspaces |
| `23pass-admins` | 23Pass | Organisation administrator |
| `23pass-sso-admins` | 23Pass | Enterprise SSO & SCIM administration |
| `23pass-billing-admins` | 23Pass | Subscriptions, billing & add-on tier management |
| `23pass-members` | 23Pass | Standard workspace member |
| `23pass-verify-admins` | 23Verify | Helpdesk caller verification & identity checks admin |
| `23pass-verify-viewers` | 23Verify | Read-only 23Verify auditor |
| `23pass-vault-admins` | 23Vault | Zero-knowledge document vault admin |
| `23pass-vault-viewers` | 23Vault | Read-only 23Vault room access |

## Examples

- [`examples/complete`](examples/complete) — Full MSP tenant baseline (EAM + Secretless SSO + My Apps tiles + Report-Only Conditional Access)
- [`examples/entra-eam-only`](examples/entra-eam-only) — Minimal Entra EAM 3FA/4FA setup
- [`examples/entra-sso-only`](examples/entra-sso-only) — Secretless Entra SSO + 23Verify/23Vault App Roles & My Apps tiles

## Official 23Step Terraform & OpenTofu Modules

| Repository | Registry Source | Site Guard (Route Guard) | 3FA Login & Enterprise SSO |
| --- | --- | --- | --- |
| [`23Step/terraform-azuread-23pass`](https://github.com/23Step/terraform-azuread-23pass) *(this repo)* | `23Step/23pass/azuread` | — *(see `azurerm`)* | Entra ID EAM 3FA/4FA, secretless WIF/SAML SSO, 15 App Roles, My Apps tiles, Conditional Access |
| [`23Step/terraform-cloudflare-23pass`](https://github.com/23Step/terraform-cloudflare-23pass) | `23Step/23pass/cloudflare` | Customer-owned Edge Worker (`@23pass/node`) + custom domains / routes | Cloudflare Zero Trust Access OIDC IdP (`pkce_enabled = true`) + policies & apps |
| [`23Step/terraform-aws-23pass`](https://github.com/23Step/terraform-aws-23pass) | `23Step/23pass/aws` | ECS Fargate `23pass-authd` proxy sidecar + Secrets Manager | AWS Cognito User Pool OIDC IdP + app client |
| [`23Step/terraform-google-23pass`](https://github.com/23Step/terraform-google-23pass) | `23Step/23pass/google` | Sydney Cloud Run v2 `23pass-authd` sidecar/service + Secret Manager | GCP Identity Platform / Firebase Auth OIDC IdP |
| [`23Step/terraform-azurerm-23pass`](https://github.com/23Step/terraform-azurerm-23pass) | `23Step/23pass/azurerm` | Azure Container Apps `23pass-authd` sidecar + Key Vault | — *(see `azuread`)* |
| [`23Step/terraform-kubernetes-23pass`](https://github.com/23Step/terraform-kubernetes-23pass) | `23Step/23pass/kubernetes` | Hardened `23pass-authd` Deployment, Service, PDB, NetworkPolicy + NGINX/Traefik/Envoy-Istio wiring | — |
| [`23Step/terraform-okta-23pass`](https://github.com/23Step/terraform-okta-23pass) | `23Step/23pass/okta` | — | Okta OIDC/SAML Dashboard SSO, 9 RBAC groups, bookmark tiles + upstream OIDC 3FA IdP & discovery routing |
| [`23Step/terraform-auth0-23pass`](https://github.com/23Step/terraform-auth0-23pass) | `23Step/23pass/auth0` | — | Auth0 Enterprise OIDC connection + Node 22 Post-Login Action enforcing `kyc_strength`, country & FIDO2 hardware keys |
| [`23Step/terraform-keycloak-23pass`](https://github.com/23Step/terraform-keycloak-23pass) | `23Step/23pass/keycloak` | — | Keycloak (`keycloak/keycloak`) OIDC/SAML Dashboard SSO, 9 RBAC groups + upstream OIDC broker with claim mappers |
| [`23Step/terraform-pingone-23pass`](https://github.com/23Step/terraform-pingone-23pass) | `23Step/23pass/pingone` | — | PingOne OIDC/SAML Dashboard SSO, 9 RBAC groups + upstream external OIDC 3FA IdP |

## Testing

- **Unit tests (zero credentials):** `terraform test` (or `tofu test`) runs mocked contract suites in [`tests/`](tests/).
- **Live Entra ID sandbox E2E:** See [`docs/e2e-testing.md`](docs/e2e-testing.md) for configuring secretless GitHub Actions OIDC against a disposable Entra ID P1 sandbox tenant (`terraform test -test-directory=tests/integration`).

## Reference

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.6.0 |
| <a name="requirement_azuread"></a> [azuread](#requirement\_azuread) | >= 3.0.0, < 4.0.0 |
| <a name="requirement_msgraph"></a> [msgraph](#requirement\_msgraph) | >= 0.3.0, < 1.0.0 |

## Providers

No providers.

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_conditional_access"></a> [conditional\_access](#module\_conditional\_access) | ./modules/conditional-access | n/a |
| <a name="module_entra_eam"></a> [entra\_eam](#module\_entra\_eam) | ./modules/entra-eam | n/a |
| <a name="module_entra_sso"></a> [entra\_sso](#module\_entra\_sso) | ./modules/entra-sso | n/a |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_ca_allow_no_break_glass_exclusion"></a> [ca\_allow\_no\_break\_glass\_exclusion](#input\_ca\_allow\_no\_break\_glass\_exclusion) | Safety override allowing state = "enabled" without break-glass exclusions (not recommended). | `bool` | `false` | no |
| <a name="input_ca_display_name"></a> [ca\_display\_name](#input\_ca\_display\_name) | Display name of the Microsoft Entra Conditional Access policy. | `string` | `"23Pass - Require Verified MFA (Entra EAM)"` | no |
| <a name="input_ca_excluded_applications"></a> [ca\_excluded\_applications](#input\_ca\_excluded\_applications) | Optional cloud applications excluded from the Conditional Access policy. | `list(string)` | `[]` | no |
| <a name="input_ca_excluded_groups"></a> [ca\_excluded\_groups](#input\_ca\_excluded\_groups) | Break-glass security group Object IDs excluded from the Conditional Access policy. | `list(string)` | `[]` | no |
| <a name="input_ca_excluded_users"></a> [ca\_excluded\_users](#input\_ca\_excluded\_users) | Break-glass user Object IDs excluded from the Conditional Access policy. | `list(string)` | `[]` | no |
| <a name="input_ca_included_applications"></a> [ca\_included\_applications](#input\_ca\_included\_applications) | Target cloud applications for the Conditional Access policy. | `list(string)` | <pre>[<br/>  "Office365"<br/>]</pre> | no |
| <a name="input_ca_included_groups"></a> [ca\_included\_groups](#input\_ca\_included\_groups) | Security group Object IDs included in the Conditional Access policy. | `list(string)` | `[]` | no |
| <a name="input_ca_included_roles"></a> [ca\_included\_roles](#input\_ca\_included\_roles) | Entra directory role template IDs included in the Conditional Access policy. | `list(string)` | `[]` | no |
| <a name="input_ca_included_users"></a> [ca\_included\_users](#input\_ca\_included\_users) | Users included in the Conditional Access policy (for example, ["All"]). | `list(string)` | `[]` | no |
| <a name="input_ca_sign_in_frequency_hours"></a> [ca\_sign\_in\_frequency\_hours](#input\_ca\_sign\_in\_frequency\_hours) | Optional Conditional Access re-authentication frequency in hours. | `number` | `null` | no |
| <a name="input_ca_state"></a> [ca\_state](#input\_ca\_state) | Conditional Access policy state. Defaults to report-only ("enabledForReportingButNotEnforced"). | `string` | `"enabledForReportingButNotEnforced"` | no |
| <a name="input_eam_discovery_url"></a> [eam\_discovery\_url](#input\_eam\_discovery\_url) | 23Pass OIDC Discovery URL for Entra EAM. | `string` | `"https://auth.23pass.com/.well-known/openid-configuration"` | no |
| <a name="input_eam_display_name"></a> [eam\_display\_name](#input\_eam\_display\_name) | Display name shown to users during Entra MFA prompts (immutable after creation). | `string` | `"23Pass Verified 3FA"` | no |
| <a name="input_eam_entra_app_display_name"></a> [eam\_entra\_app\_display\_name](#input\_eam\_entra\_app\_display\_name) | Display name for the created Entra EAM App Registration. | `string` | `"23Pass External Authentication Method"` | no |
| <a name="input_eam_entra_app_sign_in_audience"></a> [eam\_entra\_app\_sign\_in\_audience](#input\_eam\_entra\_app\_sign\_in\_audience) | Sign-in audience for the EAM App Registration ("AzureADMyOrg" or "AzureADMultipleOrgs"). | `string` | `"AzureADMyOrg"` | no |
| <a name="input_eam_exclude_group_object_ids"></a> [eam\_exclude\_group\_object\_ids](#input\_eam\_exclude\_group\_object\_ids) | Entra security group Object IDs excluded from 23Pass EAM (for example, break-glass groups). | `list(string)` | `[]` | no |
| <a name="input_eam_existing_entra_app_id"></a> [eam\_existing\_entra\_app\_id](#input\_eam\_existing\_entra\_app\_id) | Optional existing Entra App Registration Client ID (GUID) to reuse instead of creating a new one. | `string` | `null` | no |
| <a name="input_eam_grant_admin_consent"></a> [eam\_grant\_admin\_consent](#input\_eam\_grant\_admin\_consent) | Grant tenant-wide admin consent for minimal openid/profile scopes on the EAM Service Principal. | `bool` | `true` | no |
| <a name="input_eam_include_all_users"></a> [eam\_include\_all\_users](#input\_eam\_include\_all\_users) | Enable 23Pass EAM for all users in the Entra tenant. | `bool` | `false` | no |
| <a name="input_eam_include_group_object_ids"></a> [eam\_include\_group\_object\_ids](#input\_eam\_include\_group\_object\_ids) | Entra security group Object IDs enabled for 23Pass EAM (used when eam\_include\_all\_users = false). | `list(string)` | `[]` | no |
| <a name="input_eam_pass23_authorize_endpoint"></a> [eam\_pass23\_authorize\_endpoint](#input\_eam\_pass23\_authorize\_endpoint) | 23Pass OIDC authorization endpoint used as the Web Redirect URI for the EAM App Registration. | `string` | `"https://auth.23pass.com/oidc/authorize"` | no |
| <a name="input_eam_pass23_oidc_client_id"></a> [eam\_pass23\_oidc\_client\_id](#input\_eam\_pass23\_oidc\_client\_id) | 23Pass OIDC Provider client\_id (required when enable\_entra\_eam = true). | `string` | `null` | no |
| <a name="input_eam_state"></a> [eam\_state](#input\_eam\_state) | State of the Entra EAM policy: "enabled" or "disabled". | `string` | `"enabled"` | no |
| <a name="input_enable_conditional_access"></a> [enable\_conditional\_access](#input\_enable\_conditional\_access) | Deploy a break-glass-safe Microsoft Entra Conditional Access policy requiring MFA (satisfied by 23Pass EAM). Defaults to report-only mode. | `bool` | `false` | no |
| <a name="input_enable_entra_eam"></a> [enable\_entra\_eam](#input\_enable\_entra\_eam) | Deploy 23Pass as a Microsoft Entra ID External Authentication Method (EAM) for verified 3FA/4FA. | `bool` | `true` | no |
| <a name="input_enable_entra_sso"></a> [enable\_entra\_sso](#input\_enable\_entra\_sso) | Deploy a secretless Microsoft Entra ID Enterprise Application for 23Pass, 23Verify, and 23Vault SSO. | `bool` | `false` | no |
| <a name="input_owners"></a> [owners](#input\_owners) | Optional set of Entra object IDs assigned as owners of created App Registrations and Service Principals. | `set(string)` | `[]` | no |
| <a name="input_sso_app_role_assignment_required"></a> [sso\_app\_role\_assignment\_required](#input\_sso\_app\_role\_assignment\_required) | Require explicit Entra user or group assignment on the 23Pass Enterprise App. | `bool` | `true` | no |
| <a name="input_sso_create_vault_my_apps_tile"></a> [sso\_create\_vault\_my\_apps\_tile](#input\_sso\_create\_vault\_my\_apps\_tile) | Create a dedicated 23Vault tile in Microsoft 365 App Launcher / Entra My Apps. | `bool` | `false` | no |
| <a name="input_sso_create_verify_my_apps_tile"></a> [sso\_create\_verify\_my\_apps\_tile](#input\_sso\_create\_verify\_my\_apps\_tile) | Create a dedicated 23Verify tile in Microsoft 365 App Launcher / Entra My Apps. | `bool` | `false` | no |
| <a name="input_sso_display_name"></a> [sso\_display\_name](#input\_sso\_display\_name) | Optional display name for the 23Pass Entra Enterprise Application. | `string` | `null` | no |
| <a name="input_sso_group_role_assignments"></a> [sso\_group\_role\_assignments](#input\_sso\_group\_role\_assignments) | Optional map of Entra security groups assigned to 23Pass, 23Verify, or 23Vault App Roles. | <pre>map(object({<br/>    group_object_id = string<br/>    app_role_value  = string<br/>  }))</pre> | `{}` | no |
| <a name="input_sso_org_slug"></a> [sso\_org\_slug](#input\_sso\_org\_slug) | 23Pass organisation slug (required when enable\_entra\_sso = true). | `string` | `null` | no |
| <a name="input_sso_pass23_app_origin"></a> [sso\_pass23\_app\_origin](#input\_sso\_pass23\_app\_origin) | Canonical origin URL of the 23Pass Dashboard. | `string` | `"https://app.23pass.com.au"` | no |
| <a name="input_sso_protocol"></a> [sso\_protocol](#input\_sso\_protocol) | Enterprise SSO protocol: "oidc" (recommended with Workload Identity Federation) or "saml". | `string` | `"oidc"` | no |
| <a name="input_sso_vault_app_url"></a> [sso\_vault\_app\_url](#input\_sso\_vault\_app\_url) | Launch URL for the optional 23Vault My Apps tile. | `string` | `"https://www.23vault.com.au/app"` | no |
| <a name="input_sso_verify_app_url"></a> [sso\_verify\_app\_url](#input\_sso\_verify\_app\_url) | Launch URL for the optional 23Verify My Apps tile. | `string` | `"https://www.23verify.com.au/app"` | no |
| <a name="input_sso_workload_identity_subject"></a> [sso\_workload\_identity\_subject](#input\_sso\_workload\_identity\_subject) | 23Pass runtime Workload Identity Federation subject ID for secretless OIDC client authentication. | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_conditional_access"></a> [conditional\_access](#output\_conditional\_access) | Outputs from the conditional-access submodule (null when enable\_conditional\_access = false). |
| <a name="output_entra_eam"></a> [entra\_eam](#output\_entra\_eam) | Outputs from the entra-eam submodule (null when enable\_entra\_eam = false). |
| <a name="output_entra_sso"></a> [entra\_sso](#output\_entra\_sso) | Outputs from the entra-sso submodule (null when enable\_entra\_sso = false). |
<!-- END_TF_DOCS -->

## Security & License

- See [SECURITY.md](SECURITY.md) for responsible disclosure.
- Licensed under the [MIT License](LICENSE).
