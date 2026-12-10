# `terraform test`

`terraform test` runs tests defined in `.tftest.hcl` or `.tftest.json` files. Tests can check module behavior and assertions, and test runs that use `apply` can create real infrastructure.

Terraform 1.6 and later supports the Terraform test framework:

```shell
terraform test
```

## Safe test design

- Use a dedicated test account, project, or isolated environment for tests that create infrastructure.
- Keep test resources small and low-risk, and set explicit cleanup expectations.
- Do not assume cleanup will succeed after an interrupted run; check the test environment for leftovers.
- Do not use production state or credentials for disposable integration tests.
- Keep secrets out of test fixtures and logs.

Tests can use `plan` runs for assertions without creating resources, or `apply` runs when integration behavior must be verified. Treat any apply-based test as a real deployment with costs and permissions.

## References

- [`terraform test`](https://developer.hashicorp.com/terraform/cli/commands/test)
- [Terraform tests](https://developer.hashicorp.com/terraform/language/tests)
