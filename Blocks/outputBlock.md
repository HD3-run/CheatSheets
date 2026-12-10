# `output` block

An `output` block publishes a value from a module. Root-module outputs are available through the CLI or automation after an apply; child-module outputs form part of that module's interface and can be consumed by its parent.

```hcl
output "bucket_name" {
  description = "Name of the application logs bucket"
  value       = aws_s3_bucket.logs.bucket
}
```

In the root module, inspect outputs with:

```shell
terraform output
terraform output bucket_name
```

A parent module can refer to a child module's output as `module.<module_name>.<output_name>`, for example `module.network.vpc_id`.

## Sensitive outputs

Set `sensitive = true` when an output could expose confidential data:

```hcl
output "service_password" {
  value     = var.service_password
  sensitive = true
}
```

Sensitive outputs are redacted in normal CLI output, but remain in state and may be exposed by authorized state or JSON inspection. Do not treat this flag as encryption or access control.

Use outputs to expose values consumers actually need. Avoid publishing entire resource objects or secrets merely for convenience.

## References

- [Output values](https://developer.hashicorp.com/terraform/language/values/outputs)
- [Module blocks](./moduleBlock.md)
