# Microsoft Entra ID Enterprise SSO — 23Pass, 23Verify & 23Vault

Provisions a single-tenant Microsoft Entra Enterprise Application for **23Pass Dashboard SSO** (automatically inherited by linked **23Verify** and **23Vault** workspaces) with **zero Microsoft Graph API permissions**, optional secretless **Workload Identity Federation (WIF)**, all **9 RBAC App Roles**, and optional **Microsoft 365 / Entra My Apps** launcher tiles.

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
