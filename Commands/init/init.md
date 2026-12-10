# `terraform init`

`terraform init` prepares a working directory for Terraform operations. It initializes the configured backend, installs the providers required by the root and child modules, and creates or updates local initialization metadata.

Run it when starting a checkout and after changing provider requirements, module sources, or backend configuration.

```shell
terraform init
```

## Provider lock file

For root configurations, review and commit `.terraform.lock.hcl`. It records the selected provider versions and checksums so teammates and CI can install consistent provider packages. Do not edit it by hand.

Use `-upgrade` deliberately to reselect providers within the declared version constraints:

```shell
terraform init -upgrade
```

Review the lock-file diff and run tests/plans before merging an upgrade. The dependency lock file locks providers, not remote module versions; constrain and review registry module versions separately.

## Backend changes

When backend settings change, Terraform asks how to proceed:

- `terraform init -migrate-state` copies existing state to the newly configured backend. Back up state, stop concurrent runs, and verify the destination before confirming.
- `terraform init -reconfigure` accepts the new backend configuration without copying the old state. Use it only when that is intentional.

Do not treat these flags as interchangeable. An accidental new empty backend can make Terraform propose recreating resources that are already deployed.

## Local files and credentials

The `.terraform/` directory contains local initialization data and may contain cached backend settings. Do not commit it. Keep backend credentials out of configuration and command-line arguments; use the backend's standard credential chain or protected CI configuration.

## References

- [The `init` command](https://developer.hashicorp.com/terraform/cli/commands/init)
- [Provider dependency lock file](https://developer.hashicorp.com/terraform/language/files/dependency-lock)
- [Backend migration](../../State/state-storage.md)