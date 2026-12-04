# Resource Group naming and Terraform state migration

## Current target naming

The naming module generates environment-scoped names such as:

- Dev: `rg-devops-dev-cin-001`
- QA: `rg-devops-qa-cin-001`
- Prod: `rg-devops-prod-cin-001`

Azure Resource Groups cannot be renamed in place. Changing the Terraform
configuration from a legacy name such as `rg-devops-lab` to the generated
name is therefore a resource replacement from Terraform's perspective; it
must not be treated as a cosmetic rename.

## Environment configuration layout

Environment-specific variable files are stored in `terraform/deployments/`:

- `dev/dev.tfvars`
- `qa/qa.tfvars`
- `prod/prod.tfvars`

The Azure DevOps pipeline selects `deployments/<environment>/<environment>.tfvars` based on
the environment parameter. Keep the file names aligned with the supported
`dev`, `qa`, and `prod` values.

## State layout

The existing backend remains unchanged:

- Resource group: `rg-terraform-state`
- Storage Account: `sttfstatedevopslab`
- Container: `tfstate`

The pipeline selects a distinct blob key for each environment:

| Environment | State key |
|---|---|
| Dev | `free-vm/dev.tfstate` |
| QA | `free-vm/qa.tfstate` |
| Prod | `free-vm/prod.tfstate` |

Do not point two environments at the same key. QA and Prod should start with
their own empty state unless resources already exist and are intentionally
being imported.

## Required pre-migration checks

Before any apply or state operation:

1. Confirm the selected environment and backend key in the pipeline run.
2. Back up the current state securely. From `terraform/`, after logging in
   and initializing with the current Dev key:

   ```bash
   terraform init -backend-config="key=free-vm/dev.tfstate"
   terraform state pull > dev-state-backup.json
   terraform state list
   ```

   Keep this backup outside the repository and protect it as sensitive data.
3. Inspect each listed resource and confirm whether it belongs to
   `rg-devops-lab` or to the newly generated resource group.
4. Review a fresh plan and check every create, update, and destroy action.
   Do not apply a plan that unexpectedly destroys or replaces existing
   resources.

## Safe Resource Group transition

### Case A: No resources have been applied to the new configuration

If the selected state is empty and no resources are managed by it, the plan
may show the environment resources as new. Applying would create a new
Resource Group; it would not rename or remove `rg-devops-lab`. First confirm
that the legacy group is not hosting resources that this project must retain.
Keep the legacy group until its contents and ownership have been reviewed.

### Case B: Existing resources are managed in state

Do not simply change the Resource Group name and apply. Azure cannot rename
the group, and dependent resources may require recreation or a controlled
move. Back up state, identify the exact resource IDs, and choose one of these
reviewed approaches:

- **Adopt existing resources:** only if the real Azure resource names and
  configuration match. Import resources into the intended state address and
  reconcile configuration before planning.
- **Create a parallel environment:** provision the newly named group and
  resources separately, validate them, migrate workloads/data as appropriate,
  and retire the old resources only after explicit approval.

Do not use `terraform state rm`, `terraform state mv`, `terraform import`,
`terraform init -migrate-state`, or destroy/apply as a trial-and-error fix.
Each changes state or infrastructure and must follow a reviewed resource map
and backup.

## State key changes

The Dev key is kept as `free-vm/dev.tfstate`; no state-key migration is
needed if that is already the key currently in use. QA and Prod use their own
keys and must not reuse Dev state. If the existing Dev state is stored under
a different key, first back it up and verify its contents, then perform a
deliberate backend migration with Terraform's state-migration prompt. Never
use `-reconfigure` as a substitute for migrating state.

## Deployment guardrails

- Validate and Plan can run from feature branches.
- Apply remains restricted to `master` and requires the environment approval.
- Review the exact saved plan artifact before approving Apply.
- Do not deploy QA or Prod until their networking ranges, sizing, access CIDR,
  approvals, and cost implications have been reviewed.
- The state Storage Account and container are shared backend infrastructure;
  this change does not recreate or rename them.
