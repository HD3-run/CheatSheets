# CheatSheets
**Terraform**

# Terraform-Docs

https://developer.hashicorp.com/terraform/tutorials/aws-get-started/aws-create

https://www.youtube.com/watch?v=fgp-t5SqQmM&list=PLdpzxOOAlwvI0O4PeKVV1-yJoX2AqIWuf

## Terraform learning path

- [Overview and core terms](./initials.md)
- [Production-oriented AWS web stack walkthrough](./Examples/production-web-stack/README.md)

### Core blocks

- [`terraform` block](./Blocks/terraformBlock.md)
- [`provider` block](./Blocks/providerBlock.md)
- [`resource` block](./Blocks/resourceBlock.md)
- [`data` block](./Blocks/dataBlock.md)
- [`variable` block](./Blocks/variableBlock.md)
- [`locals` block](./Blocks/localsBlock.md)
- [`output` block](./Blocks/outputBlock.md)
- [`module` block](./Blocks/moduleBlock.md)

### Variables

- [Variable definition files (`.tfvars`)](./Variables/tfvars.md)

### State

- [State fundamentals](./State/state.md)
- [State storage and backends](./State/state-storage.md)
- [State locking](./State/state-locking.md)
- [State recovery, import, and refactoring](./State/state-recovery.md)

### CLI workflow

- [`terraform fmt`](./Commands/fmt/fmt.md)
- [`terraform init`](./Commands/init/init.md)
- [`terraform validate`](./Commands/validate/validate.md)
- [`terraform test`](./Commands/test/test.md)
- [`terraform plan`](./Commands/plan/plan.md)
- [`terraform apply`](./Commands/apply/apply.md)