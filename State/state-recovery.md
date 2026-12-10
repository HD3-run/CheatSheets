# State recovery, imports, and refactoring

State operations can change which remote objects Terraform believes it manages. Treat them like production changes: stop concurrent runs, confirm the backend and workspace, preserve a protected backup, and review a plan afterward.

## Back up before a state change

For a remote backend, use its supported versioning or snapshot mechanism. For a local CLI state snapshot, `terraform state pull` writes the current state to standard output:

```shell
terraform state pull > state-backup.json
```

The resulting file can contain secrets. Store it only in encrypted, access-controlled storage; never commit it or print it to CI logs. Verify that a backup exists and can be retrieved before changing state.

## Import an existing object

Import associates an existing remote object with a resource address. It does not create the object or generate a complete resource configuration.

1. Write a resource block that represents the object.
2. Import the provider's object ID into that address.
3. Run a plan and update the configuration until it accurately represents the object.
4. Confirm the plan does not propose an unintended replacement or deletion.

The CLI import form is:

```shell
terraform import aws_s3_bucket.logs company-prod-logs
```

Terraform 1.5 and later also supports declarative `import` blocks, which can be reviewed and applied through the normal plan workflow:

```hcl
import {
  to = aws_s3_bucket.logs
  id = "company-prod-logs"
}
```

Use the import identifier required by the specific provider resource; it is not always the same as the resource's display name.

## Refactor resource addresses

Renaming a resource block or moving it into a module changes its address. If Terraform cannot recognize the move, it may propose destroying the old address and creating a new object.

Prefer a `moved` block for code-reviewed refactors:

```hcl
moved {
  from = aws_instance.app
  to   = module.application.aws_instance.app
}
```

Keep the move declaration available to all workspaces and automation that may still have the old address. Terraform 1.1 and later supports `moved` blocks. For a one-time operator-led change, `terraform state mv` can update the binding directly, but coordinate it with the team and preserve a backup.

## Forget an object without destroying it

`terraform state rm ADDRESS` removes the state binding but does not delete the remote object. If a matching resource remains in configuration, a later plan may attempt to create another object. Use this only when intentionally handing ownership to another state or management system, and ensure the new owner has imported the object before Terraform runs again.

## Recover a corrupted or deleted remote state

1. Stop all automation and operator runs for the affected state.
2. Identify the correct backend, key, workspace, and last known-good state version.
3. Preserve the current backend object and lock metadata before attempting recovery.
4. Restore the selected prior version using the backend's documented recovery process. For S3, use bucket versioning to identify and recover the state object; do not casually overwrite the live object while a run may be active.
5. Reinitialize if needed, verify the restored state with `terraform state list`, and produce a fresh plan.
6. Resolve any drift or missing bindings deliberately before allowing applies.

Do not use `terraform state push` as a routine repair tool. It can overwrite newer state and bypass the backend's normal safeguards. Use it only as part of a reviewed recovery procedure with a verified backup and no concurrent writers.

## References

- [Import existing resources](https://developer.hashicorp.com/terraform/language/import)
- [Refactoring with moved blocks](https://developer.hashicorp.com/terraform/language/moved)
- [Terraform state commands](https://developer.hashicorp.com/terraform/cli/commands/state)
- [State storage and recovery](./state-storage.md)
