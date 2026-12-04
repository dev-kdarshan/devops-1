# Multi-Region Azure Infrastructure with Terraform and Azure DevOps

A modular Infrastructure as Code project that provisions and manages three isolated Azure environments across three regions. Terraform defines the infrastructure, while an Azure DevOps YAML pipeline validates, plans and applies environment-specific changes through an approval-controlled deployment workflow.

The project was implemented end to end: all three environments were provisioned, VM access was verified over SSH, and the application infrastructure was subsequently destroyed through Terraform. The remote-state Resource Group and Storage Account were intentionally retained.

## Project at a glance

| Environment | Azure region | Region code | Virtual network CIDR | Terraform state |
|---|---|---|---|---|
| Dev | Central India | `cin` | `10.0.0.0/16` | `free-vm/dev.tfstate` |
| QA | Australia East | `aue` | `10.2.0.0/16` | `free-vm/qa.tfstate` |
| Prod | East Asia | `eas` | `10.1.0.0/16` | `free-vm/prod.tfstate` |

Each environment has its own configuration, Azure region, resource naming and remote state key. A pipeline run targets one selected environment; it does not automatically deploy all three.

## Architecture

```text
GitHub repository
       |
       | feature branch / pull request
       v
Azure Repos (pipeline source)
       |
       v
Azure DevOps YAML pipeline
       |
       +--> Validate
       |      - terraform fmt -check -recursive
       |      - terraform init -backend=false
       |      - terraform validate
       |
       +--> Plan
       |      - select environment tfvars
       |      - initialize selected remote state
       |      - generate and publish tfplan artifact
       |
       +--> Apply
              - master branch only
              - Azure DevOps Environment approval
              - apply the reviewed plan artifact
       |
       v
Azure Resource Group in selected region
       |
       +--> Virtual Network and subnet
       +--> Network Security Group
       +--> Public IP and network interface
       +--> Linux virtual machine
       
Remote state (separate, persistent backend)
Azure Storage Account / Blob container
       +--> free-vm/dev.tfstate
       +--> free-vm/qa.tfstate
       +--> free-vm/prod.tfstate
```

## Repository structure

```text
.
├── .terraform-docs.yml
├── modules/
│   ├── linux-vm/
│   │   ├── main.tf          # Linux VM and OS disk
│   │   ├── variables.tf     # VM module inputs
│   │   ├── outputs.tf       # VM outputs
│   │   └── versions.tf      # Provider and Terraform requirements
│   ├── naming/
│   │   ├── main.tf          # Centralized resource-name composition
│   │   ├── variables.tf     # Workload, environment, region and instance inputs
│   │   └── outputs.tf       # Generated resource names
│   └── networking/
│       ├── main.tf          # VNet, subnet, NSG, public IP and NIC
│       ├── variables.tf     # Network module inputs
│       ├── outputs.tf       # Network outputs
│       └── versions.tf      # Provider and Terraform requirements
├── pipelines/
│   └── azure-pipelines.yml  # Validate, Plan and approval-gated Apply
└── terraform/
    ├── backend.tf           # Existing Azure Storage remote backend
    ├── providers.tf         # AzureRM provider configuration
    ├── variables.tf         # Root module input contracts and validation
    ├── locals.tf            # Shared root-level values
    ├── main.tf              # Root composition of naming, network and VM modules
    ├── outputs.tf           # Deployment outputs
    ├── .terraform.lock.hcl  # Provider dependency lock file
    └── deployments/
        ├── dev/
        │   └── dev.tfvars
        ├── qa/
        │   └── qa.tfvars
        └── prod/
            └── prod.tfvars
```

### Why the code is structured this way

- **Root module:** composes the infrastructure modules and owns environment-level resources such as the Resource Group.
- **Naming module:** applies one predictable naming convention across resource types and environments. Region and environment codes are inputs, not scattered hard-coded strings.
- **Networking module:** encapsulates the VNet, subnet, NSG, Public IP and NIC, exposing only the outputs required by the VM module.
- **Linux VM module:** encapsulates the compute resource and OS disk configuration.
- **Environment tfvars:** hold environment-specific values without duplicating the infrastructure implementation.
- **Pipeline YAML:** uses one deployment workflow for Dev, QA and Prod rather than maintaining three separate pipelines.

## Resource naming

The naming module builds names using the pattern:

```text
<resource-type>-<workload>-<environment>-<region-code>-<instance>
```

Examples:

| Environment | Resource Group | Virtual machine |
|---|---|---|
| Dev | `rg-devops-dev-cin-001` | `vm-devops-dev-cin-001` |
| QA | `rg-devops-qa-aue-001` | `vm-devops-qa-aue-001` |
| Prod | `rg-devops-prod-eas-001` | `vm-devops-prod-eas-001` |

The existing Terraform state Storage Account is deliberately excluded from this naming module. It is shared backend infrastructure, not an environment workload resource.

## Infrastructure and network design

Each environment provisions its own regional Resource Group and network stack, together with an Ubuntu Linux VM.

- VM size: `Standard_B2ats_v2`
- Operating system: Ubuntu 22.04
- Administrator: `azureadmin`
- Authentication: SSH public key; no password-based VM login is configured by this project.
- OS disk: 64 GB, `Premium_LRS`
- VNet ranges: separate RFC1918 private address spaces for Dev, QA and Prod.
- Subnet ranges: environment-specific subnet ranges inside each VNet.

### SSH access restriction

The NSG SSH rule is scoped to the `allowed_ssh_cidr` input. Supply a trusted public source IP in CIDR notation, typically `<your-public-ip>/32`, rather than opening SSH to the internet with `0.0.0.0/0`.

The VNet CIDRs are private address ranges used for internal network addressing. They are distinct from the public source CIDR used to restrict inbound SSH.

## Remote state and environment isolation

Terraform uses the AzureRM backend with Microsoft Entra ID authentication. The backend is shared, but each environment uses a different blob key:

| Backend setting | Value |
|---|---|
| Resource Group | `rg-terraform-state` |
| Storage Account | `sttfstatedevopslab` |
| Blob container | `tfstate` |
| Authentication | Entra ID (`use_azuread_auth = true`) |

| Environment | Backend key |
|---|---|
| Dev | `free-vm/dev.tfstate` |
| QA | `free-vm/qa.tfstate` |
| Prod | `free-vm/prod.tfstate` |

This keeps each environment's resource tracking independent while reusing the same backend service. The state Storage Account and its Resource Group are managed separately from the application infrastructure and must not be included in an environment destroy operation.

The Azure identity used by the pipeline needs the permissions required to manage the target subscription resources and read/write the state blobs. Follow least-privilege practices when assigning Azure RBAC roles. Do not commit credentials, private keys, state files or sensitive pipeline variable values to the repository.

## Azure DevOps pipeline

The pipeline is defined in `pipelines/azure-pipelines.yml` and is manually triggered with an environment parameter: `dev`, `qa` or `prod`.

### Stage 1 — Validate

- Checks Terraform formatting recursively.
- Initializes Terraform without connecting to the remote backend.
- Runs `terraform validate`.

### Stage 2 — Plan

- Uses the configured Azure Resource Manager service connection with workload identity federation / OIDC.
- Selects the matching `.tfvars` file and remote state key from the environment parameter.
- Runs Terraform initialization and creates a saved `tfplan`.
- Publishes the plan as a pipeline artifact for the deployment stage.

### Stage 3 — Apply

- Runs only when the source branch is `master`.
- Uses the matching Azure DevOps Environment: `azure-free-vm-dev`, `azure-free-vm-qa` or `azure-free-vm-prod`.
- Uses the Environment's configured approval/checks as the deployment gate.
- Applies the saved plan artifact rather than generating an unrelated plan at apply time.

This separates validation and planning from the production-impacting operation. A feature-branch run can validate and plan, while Apply is protected by the master-branch condition and environment approval.

### Pipeline variables and service connection

Configure the service connection name referenced by the YAML (`sc-azure-free-vm`) using Azure Resource Manager workload identity federation. Configure these pipeline variables securely:

- `SSH_PUBLIC_KEY`: the VM administrator's public SSH key.
- `ALLOWED_SSH_CIDR`: the trusted source public IP range allowed to connect over SSH.

The pipeline maps these values to Terraform input variables at runtime. Keep private keys and credentials out of Git.

## Run the project locally

Prerequisites:

- Azure CLI authenticated to the intended subscription.
- Terraform version compatible with the repository configuration.
- Azure permissions to provision the resources and access the remote state.
- An SSH key pair and a trusted public source IP/CIDR.

From the repository root, set the runtime variables in your shell. Example for PowerShell:

```powershell
az login
$env:ARM_SUBSCRIPTION_ID = az account show --query id -o tsv
$env:TF_VAR_ssh_public_key = Get-Content "$HOME/.ssh/id_ed25519.pub" -Raw
$env:TF_VAR_allowed_ssh_cidr = "<your-public-ip>/32"

cd terraform
terraform init -backend-config="key=free-vm/dev.tfstate"
terraform fmt -check -recursive
terraform validate
terraform plan -var-file="deployments/dev/dev.tfvars"
```

For QA or Prod, initialize with that environment's state key and use its matching variable file. Do not reuse one environment's state key for another.

## Deployment verification

The completed implementation was exercised across all three configured regions:

- Dev was provisioned in Central India.
- QA was provisioned in Australia East.
- Prod was provisioned in East Asia.
- Each VM was verified by establishing SSH connectivity using the configured key and restricted source CIDR.
- Each environment was tracked through its own remote state key.

These are implementation results from this project run, not a claim that the VMs are currently running. The application Resource Groups were subsequently destroyed after verification.

## Safe teardown

Destroy one environment at a time, using the same backend key and variable file used for that environment. From the `terraform/` directory:

```powershell
# Dev
terraform init -reconfigure -backend-config="key=free-vm/dev.tfstate"
terraform destroy -var-file="deployments/dev/dev.tfvars"

# QA
terraform init -reconfigure -backend-config="key=free-vm/qa.tfstate"
terraform destroy -var-file="deployments/qa/qa.tfvars"

# Prod
terraform init -reconfigure -backend-config="key=free-vm/prod.tfstate"
terraform destroy -var-file="deployments/prod/prod.tfvars"
```

If Terraform prompts for runtime variables, supply the same `ssh_public_key` and `allowed_ssh_cidr` inputs used by the deployment. Review the destroy plan carefully and confirm that it contains only the selected environment's resources before typing `yes`.

**Preserve the backend:** the following resources are intentionally retained and must never be deleted as part of an environment teardown:

- Resource Group: `rg-terraform-state`
- Storage Account: `sttfstatedevopslab`
- Blob container: `tfstate`

After teardown, verify that the selected environment's Terraform state contains no managed resources, and separately confirm that the backend Resource Group, Storage Account, container and state blobs remain available. Destroying the application infrastructure does not mean deleting the remote-state backend.

## Cost and operational considerations

- VM compute, managed disks, Public IP addresses and other attached resources may incur charges. A VM size's free-tier eligibility does not make every associated resource free.
- Check regional quota and availability before deploying each environment.
- Review the Terraform plan and Azure Cost Management before applying.
- Use a budget and cost alerts appropriate to the subscription.
- Keep only the environments that are actively required; destroy temporary practice infrastructure after verification.

## Skills demonstrated through this implementation

- Terraform module design, input/output contracts, variables, locals and provider configuration.
- Reusable infrastructure composition and centralized resource naming.
- Environment-specific configuration and multi-region deployment.
- Azure networking fundamentals: VNets, subnets, NSGs, Public IPs and NICs.
- Linux VM provisioning and SSH key-based administration.
- Azure Storage remote state with environment-level state separation and Entra ID authentication.
- YAML pipeline design with validation, saved plans, artifacts, branch conditions and approval-gated deployment.
- Git branching, pull requests and controlled promotion of infrastructure changes.
- Infrastructure verification, state inspection and controlled teardown.

---

**Project focus:** repeatable infrastructure, explicit environment boundaries, controlled delivery and safe lifecycle management across Azure regions.
