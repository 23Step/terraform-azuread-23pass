# Changelog

All notable changes to `terraform-azuread-23pass` will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/spec/v2.0.0.html) (Keep a Changelog 1.1.0), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.0] - 2026-12-29

### Added

- Expanded `modules/entra-sso` from 9 to all **15 canonical 23Pass RBAC v2 App Roles** (`23pass-developers`, `23pass-identity-operators`, `23pass-auditors`, `23pass-billing-viewers`, `23pass-aml-admins`, and `23pass-aml-viewers` alongside the existing 9 roles) with deterministic `uuidv5` IDs and updated `group_role_assignments` validation.

## [1.0.1] - 2026-12-26

### Added

- Native Terraform & OpenTofu mocked unit test suites under `tests/` (`unit_entra_eam`, `unit_entra_sso`, `unit_conditional_access`, `unit_root_module`).
- Live Microsoft Entra ID sandbox integration test suite (`tests/integration/e2e.tftest.hcl`) and secretless GitHub Actions OIDC nightly E2E workflow (`.github/workflows/e2e-entra.yml`) with post-run Microsoft Graph orphan verification.
- Static security scanning (`Checkov` and `Trivy`), SHA-pinned GitHub Actions, Dependabot updates, and automated `terraform-docs` reference table drift checks in `.github/workflows/ci.yml`.
- Secretless Entra OIDC E2E setup documentation in `docs/e2e-testing.md` (including GitHub immutable OIDC subject guidance).

### Fixed

- Fixed `modules/conditional-access` `sign_in_frequency_hours` variable validation to short-circuit cleanly via ternary expression when left at its default `null` value.

## [1.0.0] - 2026-12-26

### Added

- Root module composing `entra-eam`, `entra-sso`, and `conditional-access` behind feature flags.
- `modules/entra-eam`: Provisions Microsoft Entra ID External Authentication Method (EAM) via `hashicorp/azuread` + `microsoft/msgraph` (`v1.0`) with single-tenant or reusable multi-tenant MSP App Registration, optional tenant-wide admin consent, and pinning outputs (`entra_tenant_id`, `entra_app_id`).
- `modules/entra-sso`: Provisions single-tenant Enterprise SSO (secretless OIDC Workload Identity Federation or SAML 2.0) with zero Microsoft Graph API permissions, all 9 RBAC App Roles (`23Pass`, `23Verify`, `23Vault`), optional Entra group-to-role assignments, and optional Microsoft 365 / Entra My Apps launcher tiles for 23Verify and 23Vault.
- `modules/conditional-access`: Provisions break-glass-safe Conditional Access MFA policies defaulting to Report-Only mode (`enabledForReportingButNotEnforced`) with precondition checks preventing accidental lockout.
- Standalone runnable examples under `examples/complete`, `examples/entra-eam-only`, and `examples/entra-sso-only`.
- GitHub Actions CI running `terraform fmt -check`, `terraform validate`, `tflint`, and OpenTofu validation.
