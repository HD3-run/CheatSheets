# `variable` block

A `variable` block declares an input to a module. Root-module variables can be set by the operator or deployment pipeline; child-module variables are set by the calling module. Variables make a module configurable without editing its implementation.

## Declaration and use

```hcl
variable "environment" {
  description = "Deployment environment"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging, or prod."
  }
}

resource "aws_s3_bucket" "logs" {
  bucket = "company-${var.environment}-logs"
}
```

The variable is referenced as `var.environment`. Without a `default`, the root module must receive a value before planning. Defaults should be used only when there is a safe and intentional default for that input.

## Type and contract

Use explicit type constraints to define the module interface and catch invalid values early. Common types include `string`, `number`, `bool`, `list(string)`, `set(string)`, `map(string)`, `object({...})`, and `tuple([...])`.

For structured inputs, use an object type rather than loosely typed maps:

```hcl
variable "service" {
  type = object({
    name          = string
    instance_type = string
    tags          = optional(map(string), {})
  })
}
```

The `optional` object-attribute modifier requires Terraform 1.3 or later.

Use `description`, `validation`, and (where appropriate) `nullable = false` to document and enforce the input contract. Validate values that the module can meaningfully check, but do not duplicate every downstream provider validation.

## Sensitive values

`sensitive = true` redacts values from many normal CLI displays; it does not encrypt or remove values from state, saved plans, or all diagnostic output. Secure those artifacts and prefer a managed secret service or short-lived identity credentials for secrets.

Terraform 1.10 and later also supports ephemeral values. Ephemeral values are omitted from state and plan files, but may be used only in supported contexts. Check the [sensitive data documentation](https://developer.hashicorp.com/terraform/language/manage-sensitive-data) before relying on them.

## Supplying values

Root-module values can come from variable definition files (`.tfvars`), environment variables (`TF_VAR_name`), CLI flags, or an automation platform. Child modules receive values through arguments in the `module` block.

See [variable definition files and precedence](../Variables/tfvars.md) for automatic loading, override order, and secret-handling guidance.

## References

- [Input variables](https://developer.hashicorp.com/terraform/language/values/variables)
- [Type constraints](https://developer.hashicorp.com/terraform/language/expressions/type-constraints)
- [Variable definition files](../Variables/tfvars.md)
