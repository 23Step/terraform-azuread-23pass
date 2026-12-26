# End-to-End (E2E) Testing & Secretless GitHub OIDC Setup

This repository runs two layers of automated testing:

1. **Tier 1 — Zero-Credential Unit & Contract Tests (`.github/workflows/ci.yml`):**
   - Runs on every pull request and push using `terraform test` and `tofu test` against [`tests/`](../tests/) with native `mock_provider` definitions (`azuread`, `msgraph`).
   - Runs `terraform fmt -check`, `terraform validate`, `TFLint`, `Checkov`, `Trivy`, and `terraform-docs --output-check`.
2. **Tier 2 — Live Microsoft Entra ID Sandbox E2E (`.github/workflows/e2e-entra.yml`):**
   - Runs nightly (`06:00 UTC`), on `main` pushes, on `v*` release tags, and on manual `workflow_dispatch`.
   - Applies [`tests/integration/e2e.tftest.hcl`](../tests/integration/e2e.tftest.hcl) against a **disposable Microsoft Entra ID P1 sandbox tenant** using **secretless GitHub Actions OIDC** (Workload Identity Federation) — zero static client secrets are stored in GitHub.
   - Automatically tears down every resource via `terraform test` plus a post-run Microsoft Graph safety sweeper.

## Prerequisites

- A dedicated, non-production **Microsoft Entra ID sandbox tenant** with at least **1 Microsoft Entra ID P1 (or P2 / M365 Business Premium / E3 / E5)** license (required by Microsoft Entra for External Authentication Methods and Conditional Access).
- Global Administrator (or Application Administrator + Privileged Role Administrator) in the sandbox tenant for one-time setup.

## One-Time Setup (Zero Static Secrets)

### 1. Create the Sandbox App Registration in Microsoft Entra ID

In the **sandbox** Entra admin center (`https://entra.microsoft.com`) -> **Identity -> Applications -> App registrations -> New registration**:

- **Name:** `github-e2e-23pass`
- **Supported account types:** *Accounts in this organizational directory only (Single tenant)*
- Click **Register** and copy:
  - **Directory (tenant) ID** -> `ENTRA_E2E_TENANT_ID`
  - **Application (client) ID** -> `ENTRA_E2E_CLIENT_ID`

### 2. Add GitHub Actions OIDC Federated Identity Credentials

On `github-e2e-23pass` -> **Certificates & secrets -> Federated credentials -> Add credential**:

- **Federated credential scenario:** *GitHub Actions deploying Azure resources*
- **Organization:** `23Step`
- **Repository:** `terraform-azuread-23pass`
- **Entity type:** `Environment`
- **GitHub environment name:** `e2e-entra`
- **Name:** `github-terraform-azuread-23pass-e2e`

> **Note (GitHub immutable OIDC subjects):** Repositories created after July 15, 2026 emit immutable OIDC subjects with numeric owner and repository IDs (`repo:<org>@<owner_id>/<repo>@<repo_id>:environment:e2e-entra`). If Azure OIDC returns `AADSTS700213`, use the exact subject printed in the GitHub Actions log (or look up `owner.id` and `id` via `gh api repos/<org>/<repo>`).

*(If you also want to run live E2E tests for `23Step/23pass-m365` using the same sandbox app, add a second Federated Credential with Repository = `23pass-m365` and Environment = `e2e-entra`.)*

### 3. Grant Sandbox Microsoft Graph Application Permissions

On `github-e2e-23pass` -> **API permissions -> Add a permission -> Microsoft Graph -> Application permissions**:

- `Application.ReadWrite.All`
- `DelegatedPermissionGrant.ReadWrite.All`
- `Group.ReadWrite.All`
- `Organization.Read.All`
- `Policy.Read.All`
- `Policy.ReadWrite.AuthenticationMethod`
- `Policy.ReadWrite.ConditionalAccess`

Click **Grant admin consent for \<Sandbox Tenant\>**.

### 4. Configure the GitHub Environment (`e2e-entra`)

In GitHub -> **Settings -> Environments -> New environment**:

1. Name it **`e2e-entra`**.
2. Under **Deployment branches and tags**, restrict to **Selected branches and tags**: `main` and `v*` (prevents untrusted fork PRs from ever requesting OIDC tokens).
3. Add **Environment variables** (these are non-secret GUIDs):
   - `ENTRA_E2E_TENANT_ID` = `<your-sandbox-tenant-guid>`
   - `ENTRA_E2E_CLIENT_ID` = `<your-sandbox-app-client-guid>`
4. *(Optional)* To test against a `23Pass` staging environment instead of production discovery metadata, also add:
   - `ENTRA_E2E_DISCOVERY_URL` = `https://auth.dev.23pass.com/.well-known/openid-configuration`
   - `ENTRA_E2E_PASS23_CLIENT_ID` = `<staging-oidc-client-id>`

### 5. Trigger Your First Live Run

Go to **Actions -> Live Entra ID Sandbox E2E -> Run workflow** to run the full apply -> idempotency plan -> destroy -> Graph cleanup verification cycle.
