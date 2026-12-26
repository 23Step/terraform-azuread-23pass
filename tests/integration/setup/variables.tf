variable "sso_org_slug" {
  type        = string
  description = "Unique CI run identifier (shared with root TF_VAR_sso_org_slug) appended to ephemeral E2E security group names."
}
