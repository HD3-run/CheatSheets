# `terraform` block

The `terraform` block configures Terraform itself for the current module. It declares the supported Terraform CLI version, provider dependencies, and (when used) the state backend. It does not configure AWS regions or create resources.

```hcl
terraform {
  required_version = ">= 1.2.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
```

## `required_version`

This is a compatibility constraint on the Terraform CLI, not an instruction to install Terraform. Choose a range that includes the versions tested by the team and required by the configuration. A lower bound alone, such as `>= 1.2.0`, permits every later version, including future major versions; define an upper bound if that matches your upgrade policy.

## `required_providers`

Each entry maps a local provider name to its source address and acceptable version range. Terraform uses these declarations during `terraform init`. The `.terraform.lock.hcl` file records the selected provider versions and checksums; review and commit it for root modules.

Provider requirements belong in each module that uses the provider. The provider configuration itself is declared separately in a `provider` block.

## Backend configuration

A backend can also be configured inside `terraform {}`:

```hcl
terraform {
  backend "s3" {
    bucket = "company-terraform-state"
    key    = "production/network/terraform.tfstate"
    region = "us-east-1"
  }
}
```

Backend initialization runs before Terraform evaluates variables and resources, so backend arguments cannot reference `var.*`, locals, or resources. Keep backend credentials out of configuration; use the backend's standard credential chain or a protected partial configuration.

## Practical rules

- A module can have only one `terraform` block; settings may be organized across multiple `.tf` files, but should not conflict.
- `required_version` and provider constraints are declarations, not installers. Install and upgrade the CLI through the team's approved toolchain.
- Run `terraform init` after changing provider requirements or backend configuration.
- Changes to backend configuration can require `terraform init -migrate-state` or `-reconfigure`; understand which operation is intended before confirming.

## References

- [Terraform block](https://developer.hashicorp.com/terraform/language/terraform)
- [Provider requirements](https://developer.hashicorp.com/terraform/language/providers/requirements)
- [Backend configuration](https://developer.hashicorp.com/terraform/language/backend)