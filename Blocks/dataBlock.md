# `data` block

A `data` block reads information from a provider about an object that already exists. It does not create, update, or delete that object. Use a resource block when Terraform should manage the object's lifecycle.

## Example

Look up the latest Amazon Linux 2023 AMI owned by Amazon:

```hcl
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

resource "aws_instance" "app" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
}
```

The data source address is `data.aws_ami.amazon_linux`; its `id` attribute is then used as the instance's AMI. Data source arguments and returned attributes are defined by the provider, so consult that provider's documentation for the exact schema.

## Evaluation and dependencies

Terraform normally reads a data source during planning. If an argument depends on a value that is unknown until apply, Terraform may defer the read until apply; its attributes will then be unknown during planning. References to data source attributes create dependency ordering automatically.

Data source results are recorded in state, and may include sensitive values. A `data` block is not a security boundary and does not guarantee that the object is public or safe to expose.

## Common uses

- Discover an image, subnet, account identity, or region.
- Read a resource created outside the current configuration.
- Consume outputs from another Terraform state with the `terraform_remote_state` data source. Treat access to that data source as access to the source state; state outputs are not a general-purpose secret-sharing mechanism.

## Resource or data source?

| Use a `resource` block when… | Use a `data` block when… |
|---|---|
| Terraform owns the object's lifecycle. | The object already exists and should only be queried. |
| The configuration may create, update, or destroy the object. | A provider lookup should return attributes for other configuration. |

## References

- [Data sources](https://developer.hashicorp.com/terraform/language/data-sources)
- [Resource blocks](./resourceBlock.md)
- [Input variables](./variableBlock.md)
