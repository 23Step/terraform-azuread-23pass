output "entra_eam" {
  description = "Outputs from the entra-eam submodule (null when enable_entra_eam = false)."
  value = var.enable_entra_eam ? {
    eam_configuration_id        = module.entra_eam[0].eam_configuration_id
    eam_resource_url            = module.entra_eam[0].eam_resource_url
    entra_tenant_id             = module.entra_eam[0].entra_tenant_id
    entra_app_id                = module.entra_eam[0].entra_app_id
    service_principal_object_id = module.entra_eam[0].service_principal_object_id
    pass23_pinning_summary      = module.entra_eam[0].pass23_pinning_summary
  } : null
}

output "entra_sso" {
  description = "Outputs from the entra-sso submodule (null when enable_entra_sso = false)."
  value = var.enable_entra_sso ? {
    entra_tenant_id                    = module.entra_sso[0].entra_tenant_id
    client_id                          = module.entra_sso[0].client_id
    application_object_id              = module.entra_sso[0].application_object_id
    service_principal_object_id        = module.entra_sso[0].service_principal_object_id
    oidc_issuer_url                    = module.entra_sso[0].oidc_issuer_url
    app_role_ids                       = module.entra_sso[0].app_role_ids
    federated_identity_credential_id   = module.entra_sso[0].federated_identity_credential_id
    my_apps_tile_service_principal_ids = module.entra_sso[0].my_apps_tile_service_principal_ids
    pass23_sso_endpoints               = module.entra_sso[0].pass23_sso_endpoints
  } : null
}

output "conditional_access" {
  description = "Outputs from the conditional-access submodule (null when enable_conditional_access = false)."
  value = var.enable_conditional_access ? {
    policy_id    = module.conditional_access[0].policy_id
    display_name = module.conditional_access[0].display_name
    state        = module.conditional_access[0].state
  } : null
}
