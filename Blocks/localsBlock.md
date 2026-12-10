# `locals` block

A `locals` block assigns names to expressions used within a module. Locals reduce repeated logic and make intent clearer; they are evaluated from configuration and cannot be set by the module caller.

```hcl
locals {
  name_prefix = "${var.environment}-${var.application}"

  common_tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_s3_bucket" "logs" {
  bucket = "${local.name_prefix}-logs"
  tags   = local.common_tags
}
```

Reference a local with `local.<name>`. The block is named `locals` (plural); local values are not declared with separate `local` blocks.

Use variables for values that callers must supply or override. Use locals for derived values, normalization, and shared expressions. Avoid turning a small configuration into layers of locals that obscure the source value.

## References

- [Local values](https://developer.hashicorp.com/terraform/language/values/locals)
- [Input variables](./variableBlock.md)
