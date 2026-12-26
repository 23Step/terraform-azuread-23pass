# Entra EAM Only Example

Minimal configuration deploying **23Pass** as a native **Microsoft Entra ID External Authentication Method (EAM)** using the `modules/entra-eam` submodule.

```bash
terraform init
terraform apply \
  -var="entra_tenant_id=<GUID>" \
  -var="pass23_oidc_client_id=<23PASS_CLIENT_ID>" \
  -var="pilot_group_object_id=<GROUP_GUID>" \
  -var="break_glass_group_object_id=<GROUP_GUID>"
```
