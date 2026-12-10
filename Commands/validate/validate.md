# `terraform validate`

`terraform validate` checks the configuration for syntax errors and internal consistency, including valid references and provider-defined argument schemas. It does not contact remote services to verify credentials, inspect live infrastructure, or prove that a plan is safe.

```shell
terraform init -backend=false
terraform validate
```

Initialization downloads the required providers and modules. For this local validation step, `-backend=false` avoids initializing or contacting the configured state backend. Use the normal backend initialization before planning or applying.

Run validation in CI after formatting and before planning. A successful validation is necessary but not a substitute for reviewing `terraform plan`.

## References

- [`terraform validate`](https://developer.hashicorp.com/terraform/cli/commands/validate)
- [`terraform init`](../init/init.md)
- [`terraform plan`](../plan/plan.md)
