# Microsoft Entra ID External Authentication Method (EAM) — 23Pass 3FA / 4FA

Provisions **23Pass** as a native **Microsoft Entra ID External Authentication Method (EAM)** using the official `hashicorp/azuread` and `microsoft/msgraph` (`v1.0`) providers.

## What This Module Creates

1. **Entra App Registration** (`azuread_application`, optional when reusing an existing multi-tenant MSP app via `existing_entra_app_id`) configured with:
   - Web redirect URI: `https://auth.23pass.com/oidc/authorize`
   - ID token issuance enabled (`implicit_grant.id_token_issuance_enabled = true`)
   - Least-privilege delegated OIDC scopes only (`openid`, `profile`)
2. **Entra Service Principal** (`azuread_service_principal`), hidden from My Apps
3. **Optional Tenant-Wide Admin Consent** (`azuread_service_principal_delegated_permission_grant`) for `openid` and `profile`
4. **External Authentication Method Policy** (`msgraph_resource` targeting `v1.0/policies/authenticationMethodsPolicy/authenticationMethodConfigurations` with `@odata.type = "#microsoft.graph.externalAuthenticationMethodConfiguration"`)

## Required Permissions

- **Entra App & Service Principal**: `Application.ReadWrite.All` (or `Application.ReadWrite.OwnedBy`)
- **Admin Consent** (when `grant_admin_consent = true`): `DelegatedPermissionGrant.ReadWrite.All` / Privileged Role Administrator
- **External Authentication Method**: `Policy.ReadWrite.AuthenticationMethod` (or Authentication Policy Administrator role)

## Usage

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

## Pinning in 23Pass

After `terraform apply`, copy `output.entra_tenant_id` and `output.entra_app_id` into your 23Pass Dashboard (**OIDC 3FA Provider -> Microsoft Entra ID client -> Entra Tenant ID & Entra App ID**) so 23Pass cryptographically pins Microsoft `id_token_hint` JWTs to your tenant and app and enforces 1-to-1 user binding.

> **Important Conditional Access note:** Use Conditional Access **Grant -> Require multifactor authentication** (`built_in_controls = ["mfa"]`), not built-in Authentication Strength policies, when enforcing Microsoft Entra External Authentication Methods.

## Reference

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.6.0 |
| <a name="requirement_azuread"></a> [azuread](#requirement\_azuread) | >= 3.0.0, < 4.0.0 |
| <a name="requirement_msgraph"></a> [msgraph](#requirement\_msgraph) | >= 0.3.0, < 1.0.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_azuread"></a> [azuread](#provider\_azuread) | >= 3.0.0, < 4.0.0 |
| <a name="provider_msgraph"></a> [msgraph](#provider\_msgraph) | >= 0.3.0, < 1.0.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [azuread_application.eam](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/application) | resource |
| [azuread_service_principal.eam](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/service_principal) | resource |
| [azuread_service_principal_delegated_permission_grant.eam_consent](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/service_principal_delegated_permission_grant) | resource |
| [msgraph_resource.entra_eam](https://registry.terraform.io/providers/microsoft/msgraph/latest/docs/resources/resource) | resource |
| [azuread_client_config.current](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/data-sources/client_config) | data source |
| [azuread_service_principal.msgraph](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/data-sources/service_principal) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_pass23_oidc_client_id"></a> [pass23\_oidc\_client\_id](#input\_pass23\_oidc\_client\_id) | The 23Pass OIDC Provider client\_id (created in 23Pass Dashboard -> OIDC 3FA Provider -> Microsoft Entra ID preset). | `string` | n/a | yes |
| <a name="input_discovery_url"></a> [discovery\_url](#input\_discovery\_url) | 23Pass OpenID Connect Discovery endpoint URL. | `string` | `"https://auth.23pass.com/.well-known/openid-configuration"` | no |
| <a name="input_display_name"></a> [display\_name](#input\_display\_name) | Display name shown to Microsoft Entra ID users during MFA prompts. Note: Microsoft Graph treats displayName as immutable after creation. | `string` | `"23Pass Verified 3FA"` | no |
| <a name="input_entra_app_display_name"></a> [entra\_app\_display\_name](#input\_entra\_app\_display\_name) | Display name for the Entra App Registration created when existing\_entra\_app\_id is null. | `string` | `"23Pass External Authentication Method"` | no |
| <a name="input_entra_app_sign_in_audience"></a> [entra\_app\_sign\_in\_audience](#input\_entra\_app\_sign\_in\_audience) | Microsoft Entra sign-in audience for the EAM App Registration. Use "AzureADMyOrg" for single-tenant deployments or "AzureADMultipleOrgs" when hosting a shared MSP multi-tenant EAM application. | `string` | `"AzureADMyOrg"` | no |
| <a name="input_exclude_group_object_ids"></a> [exclude\_group\_object\_ids](#input\_exclude\_group\_object\_ids) | Optional list of Microsoft Entra security group Object IDs excluded from 23Pass External MFA (for example, break-glass / emergency access groups). | `list(string)` | `[]` | no |
| <a name="input_existing_entra_app_id"></a> [existing\_entra\_app\_id](#input\_existing\_entra\_app\_id) | Optional existing Microsoft Entra Application (client) ID (GUID) to reuse (for example, an MSP-owned multi-tenant EAM app registration). When null, this module creates a dedicated App Registration in the target tenant. | `string` | `null` | no |
| <a name="input_grant_admin_consent"></a> [grant\_admin\_consent](#input\_grant\_admin\_consent) | Grant tenant-wide admin consent for minimal OIDC scopes (openid, profile) on the Entra EAM Service Principal. Requires Privileged Role Administrator / Application.ReadWrite.All + DelegatedPermissionGrant.ReadWrite.All. Entra EAM cannot be used until admin consent is granted. | `bool` | `true` | no |
| <a name="input_include_all_users"></a> [include\_all\_users](#input\_include\_all\_users) | Target all users in the Entra tenant (id = "all\_users"). For phased MSP rollouts, keep false and specify pilot security groups in include\_group\_object\_ids. | `bool` | `false` | no |
| <a name="input_include_group_object_ids"></a> [include\_group\_object\_ids](#input\_include\_group\_object\_ids) | List of Microsoft Entra security group Object IDs enabled to use 23Pass External MFA. Ignored when include\_all\_users is true. | `list(string)` | `[]` | no |
| <a name="input_owners"></a> [owners](#input\_owners) | Optional set of Entra object IDs assigned as owners of the created EAM App Registration and Service Principal. | `set(string)` | `[]` | no |
| <a name="input_pass23_authorize_endpoint"></a> [pass23\_authorize\_endpoint](#input\_pass23\_authorize\_endpoint) | 23Pass OIDC authorization endpoint registered as the Web Redirect URI on the Entra EAM App Registration. | `string` | `"https://auth.23pass.com/oidc/authorize"` | no |
| <a name="input_state"></a> [state](#input\_state) | State of the Entra External Authentication Method policy. Allowed values: "enabled" or "disabled". | `string` | `"enabled"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_eam_configuration_id"></a> [eam\_configuration\_id](#output\_eam\_configuration\_id) | Microsoft Graph ID of the externalAuthenticationMethodConfiguration policy resource. |
| <a name="output_eam_resource_url"></a> [eam\_resource\_url](#output\_eam\_resource\_url) | Microsoft Graph relative URL of the created External Authentication Method configuration. |
| <a name="output_entra_app_id"></a> [entra\_app\_id](#output\_entra\_app\_id) | Microsoft Entra Application (client) ID (GUID) to pin on the 23Pass OIDC 3FA client (entra\_app\_id). |
| <a name="output_entra_tenant_id"></a> [entra\_tenant\_id](#output\_entra\_tenant\_id) | Microsoft Entra Tenant ID (GUID) to pin on the 23Pass OIDC 3FA client (entra\_tenant\_id). |
| <a name="output_pass23_pinning_summary"></a> [pass23\_pinning\_summary](#output\_pass23\_pinning\_summary) | Values to configure on your 23Pass OIDC 3FA Provider client (Microsoft Entra ID preset) for cryptographic id\_token\_hint pinning and 1-to-1 user binding. |
| <a name="output_service_principal_object_id"></a> [service\_principal\_object\_id](#output\_service\_principal\_object\_id) | Object ID of the Microsoft Entra Service Principal associated with the EAM app. |
<!-- END_TF_DOCS -->
