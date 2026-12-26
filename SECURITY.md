# Security Policy

## Reporting a Vulnerability

If you discover a security issue in `terraform-azuread-23pass`, please report it privately rather than opening a public GitHub issue:

- **Email**: security@23step.com
- **Security Advisory**: Use GitHub's private vulnerability reporting on `23Step/terraform-azuread-23pass`

Please include reproduction steps, affected module path/version, and potential impact. We aim to acknowledge reports within 2 business days.

## Security Design Principles

- **Zero static secrets by default**: `modules/entra-sso` uses Workload Identity Federation (`azuread_application_federated_identity_credential`) or SAML 2.0 rather than long-lived Entra client secrets.
- **Zero Microsoft Graph permissions on SSO**: `modules/entra-sso` grants no Microsoft Graph or Azure API permissions (`required_resource_access` is omitted).
- **Minimal OIDC scopes on EAM**: `modules/entra-eam` requests only `openid` and `profile` delegated scopes required for Entra `id_token_hint` validation.
- **Anti-lockout guardrails**: `modules/conditional-access` defaults to `enabledForReportingButNotEnforced` and refuses `state = "enabled"` without break-glass exclusions unless explicitly overridden.

## CI/CD & Fork Security Model

- **Zero-secret PR & fork CI (`.github/workflows/ci.yml`)**: Runs on `push` and `pull_request` (never `pull_request_target`) with `permissions: { contents: read }`, SHA-pinned GitHub Actions, `persist-credentials: false`, `terraform test` & `tofu test` (mocked unit suites), `tflint`, Checkov, Trivy, and `terraform-docs`. No secrets or cloud credentials are exposed to external contributors or forks.
- **Maintainer-only live sandbox E2E (`.github/workflows/e2e-entra.yml`)**: Never triggered by `pull_request` or `pull_request_target`; restricted by `github.repository_owner == '23Step'` and `main` / release tags inside the protected `e2e-entra` GitHub Environment using keyless Azure OIDC Workload Identity Federation, HTTPS input validation, and an `if: always()` Graph orphan sweeper.
