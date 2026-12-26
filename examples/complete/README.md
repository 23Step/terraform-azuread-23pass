# Complete Example — Microsoft Entra ID Baseline for 23Pass, 23Verify & 23Vault

Deploys the complete MSP / enterprise Microsoft 365 baseline in a single Terraform configuration:

1. **23Pass External Authentication Method (EAM)** targeted at a pilot security group with break-glass exclusions
2. **Secretless Enterprise SSO (OIDC Workload Identity Federation)** with zero Microsoft Graph permissions, **23Verify** & **23Vault** App Role assignments, and dedicated **Microsoft 365 / Entra My Apps** launcher tiles
3. **Break-Glass-Safe Conditional Access Policy** starting in **Report-Only** mode (`enabledForReportingButNotEnforced`)

## Usage

```bash
terraform init
terraform plan \
  -var="entra_tenant_id=<GUID>" \
  -var="pass23_oidc_client_id=<23PASS_CLIENT_ID>" \
  -var="pass23_org_slug=acme-au" \
  -var="pass23_wif_subject=<23PASS_WIF_SUBJECT>" \
  -var="pilot_group_object_id=<GROUP_GUID>" \
  -var="break_glass_group_object_id=<GROUP_GUID>" \
  -var="helpdesk_group_object_id=<GROUP_GUID>" \
  -var="vault_admins_group_object_id=<GROUP_GUID>"
```
