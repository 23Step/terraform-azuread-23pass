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
