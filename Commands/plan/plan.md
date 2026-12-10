# `terraform plan`

`terraform plan` compares the configuration with the current state and remote objects, then displays proposed changes. It may refresh Terraform's view of remote objects, but it does not apply the proposed configuration changes to infrastructure.

```shell
terraform plan
```

Read the plan before applying it. In particular, identify resources marked for replacement or destruction, check the selected account/region and workspace, and understand any unknown values that will only be resolved during apply.

## Saved plans for CI/CD

For a reviewed, repeatable apply, save the plan:

```shell
terraform plan -out=tfplan
terraform show tfplan
terraform apply tfplan
```

An apply of a saved plan executes that plan without creating a new approval prompt. Protect the file as sensitive: saved plans can contain configuration, state, and secret values. Store it only in access-controlled CI artifacts, limit its lifetime, and do not commit it. A saved plan can become stale if state changes before it is applied; regenerate and review a fresh plan rather than bypassing that error.

## Useful options

- `-var-file=path.tfvars` supplies an explicit environment input file.
- `-out=tfplan` writes a saved plan for later review and apply.
- `-refresh-only` plans state updates based on remote objects without proposing configuration changes to those objects.
- `-destroy` plans removal of all objects managed by the configuration; treat it as a high-risk operation.
- `-replace=RESOURCE_ADDRESS` requests replacement of a particular instance. Prefer this over the legacy `taint` workflow when replacement is intentional.
- `-detailed-exitcode` returns 0 for no changes, 1 for an error, and 2 when changes are present; this is useful in automation.

Use `-target` only for exceptional recovery or troubleshooting. Targeted plans intentionally omit parts of the full configuration and can leave the overall system inconsistent; follow them with a normal full plan.

## Plan safety

`sensitive` values are hidden in many terminal displays, but may be present in saved plans and JSON output. Do not publish plan files or raw `terraform show -json` output to unrestricted logs. A plan is not a permanent guarantee about remote state; review and apply it promptly, and let the backend locking mechanism protect writes.

## References

- [The `plan` command](https://developer.hashicorp.com/terraform/cli/commands/plan)
- [Input variable files](../../Variables/tfvars.md)
- [Applying plans](../apply/apply.md)