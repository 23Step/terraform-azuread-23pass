# Microsoft Entra ID Enterprise SSO — 23Pass, 23Verify & 23Vault

Provisions a single-tenant Microsoft Entra Enterprise Application for **23Pass Dashboard SSO** (automatically inherited by linked **23Verify**, **23Vault**, and **23AML** workspaces) with **zero Microsoft Graph API permissions**, optional secretless **Workload Identity Federation (WIF)**, all **15 RBAC App Roles**, and optional **Microsoft 365 / Entra My Apps** launcher tiles.

## Security Highlights (Microsoft SFI Aligned)

- **Zero Microsoft Graph / Azure API permissions**: `required_resource_access` is omitted entirely; 23Pass reads role assignments directly from ID token `roles` / `groups` claims.
- **Zero Static Client Secrets**: Use `protocol = "oidc"` with `workload_identity_subject` (Workload Identity Federation) or `protocol = "saml"`.
- **Unified Ecosystem RBAC**: Publishes App Roles for `23Pass`, `23Verify` (`23pass-verify-admins`, `23pass-verify-viewers`), and `23Vault` (`23pass-vault-admins`, `23pass-vault-viewers`).

## Usage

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
| [azuread_app_role_assignment.groups](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/app_role_assignment) | resource |
| [azuread_application.my_apps_tile](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/application) | resource |
| [azuread_application.sso](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/application) | resource |
| [azuread_application_federated_identity_credential.wif](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/application_federated_identity_credential) | resource |
| [azuread_service_principal.my_apps_tile](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/service_principal) | resource |
| [azuread_service_principal.sso](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/service_principal) | resource |
| [azuread_client_config.current](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/data-sources/client_config) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_org_slug"></a> [org\_slug](#input\_org\_slug) | Your 23Pass organisation slug (found in 23Pass Dashboard -> Enterprise SSO). | `string` | n/a | yes |
| <a name="input_app_role_assignment_required"></a> [app\_role\_assignment\_required](#input\_app\_role\_assignment\_required) | Require explicit user or group assignment in Entra Enterprise Applications before users can sign in to 23Pass, 23Verify, and 23Vault. | `bool` | `true` | no |
| <a name="input_create_vault_my_apps_tile"></a> [create\_vault\_my\_apps\_tile](#input\_create\_vault\_my\_apps\_tile) | Create a dedicated linked Enterprise Application tile for 23Vault in Microsoft 365 App Launcher / Entra My Apps. | `bool` | `false` | no |
| <a name="input_create_verify_my_apps_tile"></a> [create\_verify\_my\_apps\_tile](#input\_create\_verify\_my\_apps\_tile) | Create a dedicated linked Enterprise Application tile for 23Verify in Microsoft 365 App Launcher / Entra My Apps. | `bool` | `false` | no |
| <a name="input_display_name"></a> [display\_name](#input\_display\_name) | Display name of the Microsoft Entra Enterprise Application for 23Pass. Defaults to "23Pass (<org\_slug>)". | `string` | `null` | no |
| <a name="input_group_membership_claims"></a> [group\_membership\_claims](#input\_group\_membership\_claims) | Group membership claims emitted in Entra ID tokens (in addition to App Roles). Set to ["None"] if relying solely on Entra App Roles. | `list(string)` | <pre>[<br/>  "SecurityGroup"<br/>]</pre> | no |
| <a name="input_group_role_assignments"></a> [group\_role\_assignments](#input\_group\_role\_assignments) | Optional map of Entra security group assignments to 23Pass / 23Verify / 23Vault / 23AML App Roles. Allowed app\_role\_value values: 23pass-owners, 23pass-admins, 23pass-developers, 23pass-identity-operators, 23pass-auditors, 23pass-sso-admins, 23pass-billing-admins, 23pass-billing-viewers, 23pass-members, 23pass-verify-admins, 23pass-verify-viewers, 23pass-vault-admins, 23pass-vault-viewers, 23pass-aml-admins, 23pass-aml-viewers. | <pre>map(object({<br/>    group_object_id = string<br/>    app_role_value  = string<br/>  }))</pre> | `{}` | no |
| <a name="input_hide_from_my_apps"></a> [hide\_from\_my\_apps](#input\_hide\_from\_my\_apps) | Hide the 23Pass Enterprise Application from Microsoft 365 App Launcher and Entra My Apps. | `bool` | `false` | no |
| <a name="input_owners"></a> [owners](#input\_owners) | Optional set of Entra object IDs assigned as owners of created App Registrations and Service Principals. | `set(string)` | `[]` | no |
| <a name="input_pass23_app_origin"></a> [pass23\_app\_origin](#input\_pass23\_app\_origin) | Canonical origin URL of the 23Pass Dashboard. | `string` | `"https://app.23pass.com.au"` | no |
| <a name="input_protocol"></a> [protocol](#input\_protocol) | Enterprise SSO protocol: "oidc" (recommended with Workload Identity Federation for zero static secrets) or "saml" (secretless SAML 2.0 Non-Gallery Enterprise App). | `string` | `"oidc"` | no |
| <a name="input_saml_identifier_uris"></a> [saml\_identifier\_uris](#input\_saml\_identifier\_uris) | Optional Identifier URIs to attach in "saml" mode. Leave empty when using Entra SAML blade / Non-Gallery template binding if the SP domain is not verified in your Entra tenant. | `list(string)` | `[]` | no |
| <a name="input_vault_app_url"></a> [vault\_app\_url](#input\_vault\_app\_url) | Launch URL for the optional 23Vault Entra My Apps tile. | `string` | `"https://www.23vault.com.au/app"` | no |
| <a name="input_vault_tile_display_name"></a> [vault\_tile\_display\_name](#input\_vault\_tile\_display\_name) | Display name for the optional 23Vault Entra My Apps tile. | `string` | `"23Vault"` | no |
| <a name="input_verify_app_url"></a> [verify\_app\_url](#input\_verify\_app\_url) | Launch URL for the optional 23Verify Entra My Apps tile. | `string` | `"https://www.23verify.com.au/app"` | no |
| <a name="input_verify_tile_display_name"></a> [verify\_tile\_display\_name](#input\_verify\_tile\_display\_name) | Display name for the optional 23Verify Entra My Apps tile. | `string` | `"23Verify"` | no |
| <a name="input_wif_audience"></a> [wif\_audience](#input\_wif\_audience) | Expected audience for the Microsoft Entra Federated Identity Credential. | `string` | `"api://AzureADTokenExchange"` | no |
| <a name="input_wif_issuer"></a> [wif\_issuer](#input\_wif\_issuer) | OIDC token issuer for Workload Identity Federation. | `string` | `"https://accounts.google.com"` | no |
| <a name="input_workload_identity_subject"></a> [workload\_identity\_subject](#input\_workload\_identity\_subject) | 23Pass runtime Workload Identity Federation subject ID (shown in 23Pass Dashboard -> Enterprise SSO -> Microsoft Entra ID). When set in "oidc" mode, creates a secretless Entra Federated Identity Credential. | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_app_role_ids"></a> [app\_role\_ids](#output\_app\_role\_ids) | Map of 23Pass, 23Verify, and 23Vault App Role values to their Entra GUIDs. |
| <a name="output_application_id"></a> [application\_id](#output\_application\_id) | Terraform resource ID of the created Entra Application (/applications/<object\_id>). |
| <a name="output_application_object_id"></a> [application\_object\_id](#output\_application\_object\_id) | Object ID of the created Entra Application. |
| <a name="output_client_id"></a> [client\_id](#output\_client\_id) | Application (client) ID to paste into 23Pass Dashboard -> Enterprise SSO. |
| <a name="output_entra_tenant_id"></a> [entra\_tenant\_id](#output\_entra\_tenant\_id) | Microsoft Entra Tenant ID (GUID). |
| <a name="output_federated_identity_credential_id"></a> [federated\_identity\_credential\_id](#output\_federated\_identity\_credential\_id) | ID of the secretless Workload Identity Federation credential, if created. |
| <a name="output_my_apps_tile_service_principal_ids"></a> [my\_apps\_tile\_service\_principal\_ids](#output\_my\_apps\_tile\_service\_principal\_ids) | Map of optional 23Verify / 23Vault Entra My Apps tile keys to their Service Principal Object IDs. |
| <a name="output_oidc_issuer_url"></a> [oidc\_issuer\_url](#output\_oidc\_issuer\_url) | Microsoft Entra v2.0 OIDC Issuer URL to configure in 23Pass Enterprise SSO. |
| <a name="output_pass23_sso_endpoints"></a> [pass23\_sso\_endpoints](#output\_pass23\_sso\_endpoints) | 23Pass SSO and SCIM 2.0 endpoints configured for this organisation. |
| <a name="output_service_principal_object_id"></a> [service\_principal\_object\_id](#output\_service\_principal\_object\_id) | Object ID of the created Entra Enterprise Application (Service Principal). |
<!-- END_TF_DOCS -->
