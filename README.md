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
| **Entra SSO & My Apps** | `23Step/23pass/azuread//modules/entra-sso` | Zero-Graph-permission single-tenant Enterprise App (OIDC Workload Identity Federation or SAML 2.0), all **9 App Roles** (`23Pass`, `23Verify`, `23Vault`), group role assignments, and optional **M365 / Entra My Apps** launcher tiles |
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

## Requirements

| Name | Version |
| --- | --- |
| `terraform` / `tofu` | `>= 1.6.0` |
| `hashicorp/azuread` | `>= 3.0.0, < 4.0.0` |
| `microsoft/msgraph` | `>= 0.3.0, < 1.0.0` (only required for `entra-eam` or root module) |

## Examples

- [`examples/complete`](examples/complete) — Full MSP tenant baseline (EAM + Secretless SSO + My Apps tiles + Report-Only Conditional Access)
- [`examples/entra-eam-only`](examples/entra-eam-only) — Minimal Entra EAM 3FA/4FA setup
- [`examples/entra-sso-only`](examples/entra-sso-only) — Secretless Entra SSO + 23Verify/23Vault App Roles & My Apps tiles

## Official 23Step Terraform & OpenTofu Modules

| Repository | Registry Source | Site Guard (Route Guard) | 3FA Login & Enterprise SSO |
| --- | --- | --- | --- |
| [`23Step/terraform-azuread-23pass`](https://github.com/23Step/terraform-azuread-23pass) *(this repo)* | `23Step/23pass/azuread` | — *(see `azurerm`)* | Entra ID EAM 3FA/4FA, secretless WIF/SAML SSO, 9 App Roles, My Apps tiles, Conditional Access |
| [`23Step/terraform-cloudflare-23pass`](https://github.com/23Step/terraform-cloudflare-23pass) | `23Step/23pass/cloudflare` | Customer-owned Edge Worker (`@23pass/node`) + custom domains / routes | Cloudflare Zero Trust Access OIDC IdP (`pkce_enabled = true`) + policies & apps |
| [`23Step/terraform-aws-23pass`](https://github.com/23Step/terraform-aws-23pass) | `23Step/23pass/aws` | ECS Fargate `23pass-authd` proxy sidecar + Secrets Manager | AWS Cognito User Pool OIDC IdP + app client |
| [`23Step/terraform-google-23pass`](https://github.com/23Step/terraform-google-23pass) | `23Step/23pass/google` | Sydney Cloud Run v2 `23pass-authd` sidecar/service + Secret Manager | GCP Identity Platform / Firebase Auth OIDC IdP |
| [`23Step/terraform-azurerm-23pass`](https://github.com/23Step/terraform-azurerm-23pass) | `23Step/23pass/azurerm` | Azure Container Apps `23pass-authd` sidecar + Key Vault | — *(see `azuread`)* |
| [`23Step/terraform-kubernetes-23pass`](https://github.com/23Step/terraform-kubernetes-23pass) | `23Step/23pass/kubernetes` | Hardened `23pass-authd` Deployment, Service, PDB, NetworkPolicy + NGINX/Traefik/Envoy-Istio wiring | — |
| [`23Step/terraform-okta-23pass`](https://github.com/23Step/terraform-okta-23pass) | `23Step/23pass/okta` | — | Okta OIDC/SAML Dashboard SSO, 9 RBAC groups, bookmark tiles + upstream OIDC 3FA IdP & discovery routing |
| [`23Step/terraform-auth0-23pass`](https://github.com/23Step/terraform-auth0-23pass) | `23Step/23pass/auth0` | — | Auth0 Enterprise OIDC connection + Node 22 Post-Login Action enforcing `kyc_strength`, country & FIDO2 hardware keys |
| [`23Step/terraform-keycloak-23pass`](https://github.com/23Step/terraform-keycloak-23pass) | `23Step/23pass/keycloak` | — | Keycloak (`keycloak/keycloak`) OIDC/SAML Dashboard SSO, 9 RBAC groups + upstream OIDC broker with claim mappers |
| [`23Step/terraform-pingone-23pass`](https://github.com/23Step/terraform-pingone-23pass) | `23Step/23pass/pingone` | — | PingOne OIDC/SAML Dashboard SSO, 9 RBAC groups + upstream external OIDC 3FA IdP |

## Security & License

- See [SECURITY.md](SECURITY.md) for responsible disclosure.
- Licensed under the [MIT License](LICENSE).
