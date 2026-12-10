# Terraform state

Terraform state is Terraform's record of the relationship between configuration addresses and real objects in a provider. It is not the infrastructure itself and it is not a complete copy of the configuration.

For example, Terraform records that the configuration address `aws_instance.app` refers to a particular EC2 instance ID. On later plans, Terraform uses that binding and provider data to decide what to create, update, replace, or delete.

## What state is used for

- **Object bindings:** Connects each managed resource instance to its remote object.
- **Metadata:** Tracks details Terraform needs for dependency handling and future operations.
- **Performance:** Avoids rediscovering every object on every operation.
- **Sensitive values:** Can contain provider-returned attributes and input values that should be treated as confidential.

The configuration describes the desired result; the provider API reports the current remote objects; state records Terraform's known bindings and metadata. A normal `plan` refreshes its view of remote objects before proposing changes. State can therefore be stale between operations.

Terraform expects a one-to-one relationship between a resource instance and a remote object. Avoid managing the same remote object from multiple Terraform states: each state may try to change or delete an object the other believes it owns.

## State is sensitive data

Marking a variable or output `sensitive` hides it in many CLI displays, but does **not** remove it from state or saved plan files. Protect state as production data:

- Use a remote backend with encryption at rest, access control, and audit logging.
- Grant backend access only to the identities and automation that need it.
- Do not commit state, saved plans, or state backups to source control.
- Avoid printing raw state, plan JSON, or secret values in CI logs and artifacts.

## Inspecting state safely

Use Terraform commands instead of editing the JSON file directly. State's internal format can change between Terraform versions.

```shell
terraform state list
terraform state show 'aws_instance.app'
terraform show
```

`terraform state show` and `terraform show` can reveal sensitive attributes. Treat their output accordingly. For automation, prefer supported commands and JSON output rather than writing code that edits the state format.

## State-changing commands

These commands change Terraform's state, not necessarily the remote infrastructure:

- `terraform state mv` changes a resource's address while retaining its binding. For configuration refactors shared with a team, a `moved` block is often safer because the move is recorded in code.
- `terraform state rm` removes a binding from state but leaves the remote object running. Terraform may propose creating a new object for the still-configured address.
- `terraform import` associates an existing object with a resource address. Importing does not write the resource configuration for you; define and review that configuration as well.
- `terraform state pull` downloads raw state. It may expose secrets; never pipe it to public logs or commit its output.

Before any state mutation, stop concurrent runs, take a protected backup, confirm the exact workspace and address, and review the plan afterward. Do not edit `terraform.tfstate` by hand.

## Drift and refresh

Drift is a difference between the configuration/state and the real infrastructure, often caused by a manual change outside Terraform. A normal plan refreshes remote information and shows the resulting proposed actions; it does not automatically apply them.

Choose the correction based on intent:

- If the manual change is desired, update the configuration to match it.
- If the configuration is authoritative, review and apply the plan that restores it.
- To update state from remote reality without changing infrastructure, save and review a refresh-only plan, then apply that exact plan:

  ```shell
  terraform plan -refresh-only -out=refresh.tfplan
  terraform show refresh.tfplan
  terraform apply refresh.tfplan
  ```

  Protect the saved plan because it may contain sensitive values.
- If the object already exists but is not tracked, use an import workflow and add matching configuration.

Avoid the legacy `terraform refresh` command in automation; it can update state without giving the same review step as a refresh-only plan.

## Related topics

- [State storage and backends](./state-storage.md)
- [State locking and concurrent runs](./state-locking.md)
- [Terraform's state reference](https://developer.hashicorp.com/terraform/language/state)
- [State commands](https://developer.hashicorp.com/terraform/cli/commands/state)
