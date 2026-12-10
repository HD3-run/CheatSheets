# `provider` block

A `provider` block configures an installed provider for a module: for example, which AWS region or role to use. It is separate from `required_providers`, which declares the provider's source and permitted version.

```hcl
provider "aws" {
  region = "us-east-1"
}
```

Resources and data sources use the default configuration unless they select an alias. Keep authentication outside the block where possible, using the provider's standard credential chain, workload identity, or an assumed role. Never commit static credentials.

## Multiple configurations

Use aliases when one root module must use more than one provider configuration, such as separate regions or accounts:

```hcl
provider "aws" {
  region = "us-east-1"
}

provider "aws" {
  alias  = "eu"
  region = "eu-west-1"
}

resource "aws_s3_bucket" "logs" {
  provider = aws.eu
  bucket   = "example-eu-logs"
}
```

The unaliased provider is the default. The `provider` meta-argument selects the aliased configuration for a resource or data source. Ensure the role/account configuration and permissions match the environment being targeted; using the wrong account is a common cause of serious deployment errors.

## Child modules

Provider configurations are normally defined in the root module and passed to child modules. A reusable child module should declare its provider requirements and use the provider, but should not hard-code credentials or define its own account/region configuration. When a child needs an alias, pass it explicitly using the module's `providers` map.

## References

- [Provider configuration](https://developer.hashicorp.com/terraform/language/providers/configuration)
- [Provider requirements](https://developer.hashicorp.com/terraform/language/providers/requirements)
- [Provider aliases and child modules](https://developer.hashicorp.com/terraform/language/modules/develop/providers)