# Azure Hub-and-Spoke Landing Zone (Terraform)

Hub: VNet, Azure Firewall, Bastion, Application Gateway + WAF
Spoke: VNet (app, lb, appsvc, data, pe subnets), UDR, NSGs, internal LB, Linux VM, App Service,
Azure SQL (Entra ID auth only), Key Vault, Storage, Private Endpoints + Private DNS.

## Local run
    cd infra
    export ARM_SUBSCRIPTION_ID=<sub-id>
    export TF_VAR_admin_ssh_public_key="$(cat ~/.ssh/id_rsa.pub)"
    terraform init -backend-config=envs/dev.backend.hcl
    terraform fmt -recursive && terraform validate
    terraform plan -var-file=envs/dev.tfvars
    terraform apply -var-file=envs/dev.tfvars

## Before first run
1. Create the state storage account (rg-tfstate / sttfstateudit001 / tfstate) and update envs/*.backend.hcl if the name differs.
2. Edit sql_aad_admin_login and sql_aad_admin_object_id in envs/*.tfvars.
3. Azure DevOps: service connection sc-azure-landingzone (WIF), environments dev/uat/prod with approvals on uat and prod,
   pipeline variable adminSshPublicKey.

## Notes
- PaaS services are private-only. A Microsoft-hosted agent cannot reach them over the data plane.
  For first runs, set paas_public_network_access_enabled = true in dev, or use a self-hosted agent inside the VNet.
- Destroy dev after testing: terraform destroy -var-file=envs/dev.tfvars
