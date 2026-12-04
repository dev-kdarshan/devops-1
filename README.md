# azure-free-vm

One Ubuntu 22.04 VM on an Azure free account, built with two Terraform modules
and deployed by an Azure DevOps pipeline. Learning project.

## Layout

```
modules/networking   VNet, subnet, NSG (SSH only), public IP, NIC
modules/linux-vm     Linux VM, OS disk, SSH key login
terraform/           The folder you run Terraform in. Creates the resource group
                     and calls the modules:
                     deployments/dev/dev.tfvars
                     deployments/qa/qa.tfvars
                     deployments/prod/prod.tfvars
pipelines/           Azure DevOps pipeline (Validate -> Plan -> Approve -> Apply)
```

Value flow: `deployments/dev/dev.tfvars` -> `terraform/variables.tf` -> `main.tf` (module call)
-> module `variables.tf` -> module `main.tf`. Module outputs flow back
(`module.networking.network_interface_id` -> `linux_vm`).

Environment configurations live in `terraform/deployments/`:

- `dev/dev.tfvars` — development settings and `free-vm/dev.tfstate`
- `qa/qa.tfvars` — QA settings and `free-vm/qa.tfstate`
- `prod/prod.tfvars` — production settings and `free-vm/prod.tfstate`

The pipeline selects the matching `.tfvars` file and remote state key from the
`environment` parameter. The Storage Account, container and backend are shared;
only the state blob key differs by environment.

## 1. One-time: create the state storage (by hand, not Terraform)

Pick a globally unique name (lowercase letters and digits, 3-24 chars) and use it
in `terraform/backend.tf` in place of `sttfstateCHANGEME`.

```bash
SA=sttfstate<unique-suffix>

az group create -n rg-terraform-state -l centralindia

az storage account create -n $SA -g rg-terraform-state -l centralindia \
  --sku Standard_LRS --kind StorageV2 --access-tier Hot \
  --min-tls-version TLS1_2 --allow-blob-public-access false

# Give yourself blob access first, then create the container with Entra ID
SA_ID=$(az storage account show -n $SA -g rg-terraform-state --query id -o tsv)
ME=$(az ad signed-in-user show --query id -o tsv)
az role assignment create --assignee $ME --role "Storage Blob Data Contributor" --scope $SA_ID
az storage container create --name tfstate --account-name $SA --auth-mode login
```

(Role assignments can take a minute or two to apply.)

## 2. Run locally

```bash
az login
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
export TF_VAR_ssh_public_key="$(cat ~/.ssh/id_ed25519.pub)"
export TF_VAR_allowed_ssh_cidr="<your-public-ip>/32"

cd terraform
terraform init -backend-config="key=free-vm/dev.tfstate"
terraform plan  -var-file=deployments/dev/dev.tfvars
terraform apply -var-file=deployments/dev.tfvars
```

Before the first commit run `terraform fmt -recursive` (the pipeline fails on
unformatted files) and commit the generated `.terraform.lock.hcl`.

## 3. Pipeline setup (Azure DevOps)

1. **Service connection:** Project settings > Service connections > Azure Resource
   Manager > Workload Identity federation. Name it `sc-azure-free-vm` (or change
   `serviceConnection` in the YAML).
2. **Permissions for that identity:** `Contributor` on the subscription, and
   `Storage Blob Data Contributor` on the state storage account.
3. **Environment:** Pipelines > Environments > create `azure-free-vm-dev`, then
   Approvals and checks > Approvals > add yourself. This is the manual approval
   before Apply.
4. **Variables:** in the pipeline, add `SSH_PUBLIC_KEY` and `ALLOWED_SSH_CIDR`.
5. **Create the pipeline** from `pipelines/azure-pipelines.yml` and run it manually.
   If it waits forever for an agent, request the free parallelism grant for your
   organization.

## 4. Connect

```bash
ssh azureadmin@<public ip from the terraform output>
```

## Cost notes

- Only free-tier VM sizes are accepted (validated in the `linux-vm` module).
- The Standard static public IP is likely billed. Check Cost analysis.
- Set a budget alert in Cost Management.
- When you finish practising: `terraform destroy -var-file=deployments/dev/dev.tfvars`
  (from `terraform/`, after `init`). The state storage account is separate and
  not removed by this.
