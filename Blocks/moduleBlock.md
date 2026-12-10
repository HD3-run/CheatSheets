# `module` block

A module is a collection of Terraform files managed as one unit. The root module is the directory where Terraform runs; a `module` block calls a child module and passes it input values. Modules help reuse and compose infrastructure, but each module should have a clear responsibility and stable interface.

## Local module example

```hcl
module "network" {
  source     = "./modules/network"
  cidr_block = var.vpc_cidr
  environment = var.environment
}
```

The child module declares matching `variable` blocks and can expose results through `output` blocks. The caller uses those results as `module.network.<output_name>`.

## Sources and versioning

`source` identifies where Terraform obtains a module: a local path, the public or private registry, or a supported VCS source. For registry modules, specify a reviewed version constraint:

```hcl
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"

  name = var.environment
  cidr = var.vpc_cidr
}
```

The `version` argument is for registry modules; it is not used with local paths. Review module releases and changelogs, test upgrades, and pin sources according to the organization's reproducibility policy. Terraform's provider lock file does not lock remote module versions.

## Providers and boundaries

Provider configurations are normally defined in the root module and passed to child modules. A reusable child module should declare which provider source and versions it requires, but should generally not configure credentials or hard-code a particular region/account.

Use the `providers` argument when a child module must receive a specific aliased provider configuration. Use separate root modules or states when environments need different security, ownership, or lifecycle boundaries.

## Good module design

- Keep inputs typed, documented, and validated where useful.
- Expose only outputs callers need.
- Avoid modules that simply wrap one resource without adding meaningful reuse or policy.
- Keep provider configuration and credentials outside reusable modules.
- Test module changes and review the plan at the root configuration that consumes them.

## References

- [Module syntax](https://developer.hashicorp.com/terraform/language/modules/syntax)
- [Module sources](https://developer.hashicorp.com/terraform/language/modules/sources)
- [Module versioning](https://developer.hashicorp.com/terraform/language/modules/sources#version)
