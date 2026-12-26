# Entra SSO Only Example

Minimal configuration deploying secretless **Microsoft Entra ID OIDC Workload Identity Federation** for **23Pass**, **23Verify**, and **23Vault** with zero Microsoft Graph permissions and Microsoft 365 / Entra My Apps launcher tiles.

```bash
terraform init
terraform apply \
  -var="entra_tenant_id=<GUID>" \
  -var="pass23_org_slug=acme-au" \
  -var="pass23_wif_subject=<23PASS_WIF_SUBJECT>"
```
