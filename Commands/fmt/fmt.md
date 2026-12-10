# `terraform fmt`

`terraform fmt` rewrites Terraform files into Terraform's canonical style. Run it before review so formatting-only changes do not obscure logic changes.

```shell
terraform fmt -recursive
```

In CI, check formatting without modifying files:

```shell
terraform fmt -check -recursive
```

Formatting does not verify that arguments, provider schemas, or references are valid. Follow it with `terraform validate` and a plan. Review any formatter changes as ordinary code changes.

## References

- [`terraform fmt`](https://developer.hashicorp.com/terraform/cli/commands/fmt)
- [`terraform validate`](../validate/validate.md)
