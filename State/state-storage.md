# State storage and backends

A backend determines where Terraform stores state and, for some backends, how it coordinates concurrent operations. The backend is configured in the `terraform` block; provider configuration is separate.

## Local versus remote state

| Storage | Appropriate use | Main operational concern |
|---|---|---|
| Local (`terraform.tfstate`) | Learning, experiments, or carefully controlled single-user work | The state is tied to one machine unless backed up and shared safely. It is easy to lose or accidentally commit. |
| Remote backend | Team and CI/CD use | Requires deliberate access control, encryption, recovery, and locking configuration. |

For shared or production environments, use a remote backend rather than sharing a local state file through Git, chat, or a network drive. Remote storage is not automatically safe: configure it with least privilege, encryption, versioning or another recovery mechanism, auditability, and locking where supported.

## S3 backend example

The S3 bucket must exist before Terraform initializes this backend. Keep the bucket in a separate bootstrap stack or have the platform team provision it; a state backend cannot safely depend on resources that require that same state to be initialized.

```hcl
terraform {
  required_version = ">= 1.10.0"

  backend "s3" {
    bucket       = "company-terraform-state"
    key          = "production/network/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

This example uses S3-native lock files, supported by Terraform 1.10 and later. If a project supports older Terraform versions, choose a compatible locking strategy and test it before changing the version constraint. See [state locking](./state-locking.md).

## Production design considerations

### Isolation

Use a distinct state for each independently operated environment or system, such as `production/network` and `staging/network`. A state is a coordination and access boundary: a user able to change it may be able to affect every object it tracks.

Terraform CLI workspaces can create multiple state instances from one configuration, but they do not provide separate credentials or strong security isolation by themselves. For environments with different trust, access, or lifecycle requirements, separate root configurations and backend keys (and often separate cloud accounts) are easier to govern.

### Access and encryption

- Use workload identity or an assumed IAM role rather than static AWS keys in Terraform files.
- Scope permissions to the intended bucket prefix and lock file, and separate production access from development access.
- Enable S3 bucket versioning so an operator can recover from accidental state overwrite or deletion.
- Require encryption in transit and at rest; use a customer-managed KMS key when policy requires control over key access and rotation.
- Enable audit logging for state and lock-file access.
- Do not grant broad `s3:DeleteObject` access to state objects without a documented operational need. Lock-file operations do require permission to delete the lock object.

The S3 backend's required permissions vary with workspace use and locking. Use HashiCorp's [S3 backend permission reference](https://developer.hashicorp.com/terraform/language/backend/s3#permissions-required) to scope the policy; do not copy a broad example policy without reviewing its resources and actions.

### Backend configuration and credentials

Backend initialization happens before Terraform evaluates normal variables and resources. Backend settings therefore cannot use `var.*`, locals, or resource references. Keep credentials out of the backend block, `-backend-config` arguments, and source control. Prefer the standard AWS credential chain (for example, an execution role or OIDC-based role assumption).

For values that differ by environment, use a partial backend configuration and a protected backend config file or CI-provided settings. Be aware that backend configuration can be cached under `.terraform` and may be included in saved plan files; do not place secrets there.

## Changing a backend

Changing backend type or location is a state migration, not merely a code edit:

1. Stop other Terraform runs for the state.
2. Back up the current state to protected storage.
3. Change the backend configuration.
4. Run `terraform init -migrate-state` and confirm the migration prompt.
5. Verify the destination state and run a normal plan before resuming automation.

`terraform init -reconfigure` tells Terraform to use the new backend configuration without migrating the existing state. Use it only when that is intentional (for example, initializing a genuinely new state); otherwise it can leave the destination empty while the old state remains elsewhere.

Never copy state into a new backend while concurrent runs are active. Confirm the account, bucket, key, workspace, and resulting plan before applying changes.

## References

- [Backend configuration](https://developer.hashicorp.com/terraform/language/backend)
- [S3 backend](https://developer.hashicorp.com/terraform/language/backend/s3)
- [Terraform state](./state.md)
- [Terraform state locking](./state-locking.md)
