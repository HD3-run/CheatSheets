# `terraform apply`

`terraform apply` executes a plan and changes remote infrastructure. In an interactive terminal, Terraform normally creates a fresh plan, shows it, and asks for approval.

```shell
terraform apply
```

Review the proposed actions before approving. Confirm the working directory, account, region, workspace, state backend, and any resource replacements or deletions. The fact that a plan is syntactically valid does not mean the change is operationally safe.

## Applying a reviewed saved plan

In a controlled pipeline, create and review a saved plan, then apply that exact artifact:

```shell
terraform plan -out=tfplan
terraform show tfplan
terraform apply tfplan
```

The saved-plan apply does not prompt for approval; approval must happen in the protected pipeline before this command runs. Restrict access to the plan artifact because it may contain sensitive values, and discard it after use. If the state changed after planning, Terraform may reject the stale plan; create and review a new one.

## Automation and operational safety

- Use `-input=false` in non-interactive automation and provide required inputs through a deliberate, protected mechanism.
- Use `-auto-approve` only behind an explicit CI/CD approval and authorization process. It removes Terraform's interactive prompt; it does not make a change safe.
- Serialize applies to the same state and enable backend locking.
- Capture Terraform output securely and surface errors; do not dump state or secret values into public logs.
- After a failed or interrupted apply, do not assume nothing changed. Terraform may have completed some operations. Run a fresh plan and inspect state before retrying.

Use `-replace=RESOURCE_ADDRESS` only when an instance must be recreated and the resulting downtime/data impact is understood. Avoid routine use of `-target`; it applies only a subset of the graph and should be followed by a full plan.

## Destruction

`terraform destroy` is an apply operation that removes managed objects. Treat it as production-impacting: review the plan, verify the state and target environment, and follow the same approval and backup controls as any destructive change.

## References

- [The `apply` command](https://developer.hashicorp.com/terraform/cli/commands/apply)
- [Planning changes](../plan/plan.md)
- [State locking](../../State/state-locking.md)