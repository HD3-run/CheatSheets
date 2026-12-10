# State locking

State locking prevents two Terraform operations from writing the same state at the same time. Without a lock, concurrent plans or applies can overwrite updates or leave state inconsistent. Locking is automatic when the selected backend supports it and the operation may write state.

Locking protects one state file from concurrent Terraform writers. It does not back up state, restrict who can access cloud resources, or coordinate changes across different state files.

## S3 backend locking

For new S3 backends, use S3-native lock files:

```hcl
terraform {
  required_version = ">= 1.10.0"

  backend "s3" {
    bucket       = "company-terraform-state"
    key          = "production/network/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }
}
```

Terraform creates a lock object beside the state object (for this key, `production/network/terraform.tfstate.tflock`) while an operation holds the lock. The execution identity needs permission to read, write, and delete that lock object. Do not edit or delete the lock object manually.

The S3 backend's older DynamoDB locking option is deprecated in current Terraform documentation. Do not choose it for a new backend. For an existing backend, plan a tested migration; HashiCorp documents configuring both mechanisms during a transition.

## Waiting for a lock

If a lock is held, first determine whether another legitimate operation is running. Check CI/CD jobs, operator terminals, and the lock metadata. Wait for the active run to finish; do not start a second writer or bypass the lock.

Use `-lock-timeout` to wait for a lock instead of failing immediately:

```shell
terraform apply -lock-timeout=5m
```

Avoid `-lock=false` in normal and production workflows. It disables a safety mechanism and can cause concurrent state writes.

## Recovering from a stale lock

Use `terraform force-unlock` only when all of the following are true:

1. The operation that acquired the lock is confirmed stopped or failed and cannot resume.
2. No other user or automation is currently operating on that state.
3. You have verified that the lock ID belongs to the stale operation.

Then use the exact lock ID Terraform reported:

```shell
terraform force-unlock <LOCK_ID>
```

This command changes lock state, not infrastructure. It is intentionally dangerous: unlocking an active operation allows another writer to proceed concurrently. Never force-unlock merely because a run is slow, and never delete a lock record directly in the backend.

After recovery, run a fresh plan and inspect it before applying anything. If state may have been corrupted, stop writes and follow the backend's recovery procedure before continuing.

## Operational controls

- Serialize applies per state in CI/CD; a backend lock is a last line of defense, not a deployment queue.
- Set a reasonable lock timeout for automation and surface lock failures clearly.
- Keep backend permissions for state objects and lock objects scoped and auditable.
- Monitor abandoned jobs and define an incident procedure for stale locks.
- Do not use the same backend key for separate root configurations.

## References

- [State storage and backends](./state-storage.md)
- [HashiCorp state locking documentation](https://developer.hashicorp.com/terraform/language/state/locking)
- [S3 backend locking and permissions](https://developer.hashicorp.com/terraform/language/backend/s3#state-locking)
