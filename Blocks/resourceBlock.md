# `resource` block

A `resource` block declares an object Terraform should manage. Terraform compares the declared configuration with its state and the provider's view of the remote object, then proposes changes to converge them. It is declarative: writing a block does not create anything until an apply is approved and run.

```hcl
resource "aws_instance" "app" {
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = {
    Name        = "app"
    Environment = var.environment
  }
}
```

`aws_instance` is the resource type, supplied by the AWS provider; `app` is the local name. Together they form the address `aws_instance.app`. Arguments inside the block configure the object. Provider documentation defines the resource schema, including required arguments, optional arguments, and computed attributes.

## References and dependencies

Use resource attributes in expressions to connect objects:

```hcl
resource "aws_eip" "app" {
  domain   = "vpc"
  instance = aws_instance.app.id
}
```

The reference to `aws_instance.app.id` both supplies the instance ID and creates an implicit dependency. Terraform orders operations from these references. Use `depends_on` only for a dependency Terraform cannot infer from values.

## Multiple instances and addresses

`count` creates instances indexed by number; `for_each` creates instances keyed by stable map keys or set elements. These arguments change the resource address, for example `aws_instance.app[0]` or `aws_instance.app["blue"]`. Prefer `for_each` when instances have meaningful identities; changing a key can appear as removing one instance and creating another.

Do not use `count` and `for_each` on the same resource block. If a refactor changes addresses, use a `moved` block or a reviewed `terraform state mv` operation to preserve the state binding.

## Lifecycle and replacement

The `lifecycle` meta-argument can influence planning:

```hcl
resource "aws_instance" "app" {
  # Required resource arguments omitted here.

  lifecycle {
    create_before_destroy = true
    prevent_destroy       = true
  }
}
```

Use lifecycle rules only when their consequences are understood. `prevent_destroy` can block intentional deletion but is not a backup or security boundary; removing the resource block also removes its lifecycle rule. `ignore_changes` can conceal drift, so restrict it to attributes intentionally managed by another system.

## Import and refactoring

For existing infrastructure, define the resource configuration and import the object into its address using an `import` block or `terraform import`. Import establishes the state binding; it does not generate a complete configuration or prove that the declared settings match the remote object.

Use a `moved` block for address changes that must be understood by teammates and CI. Review the plan after an import or move and verify that it does not propose unintended replacement or deletion.

## Resource or data source?

Use a resource when Terraform should own lifecycle changes. Use a [data source](./dataBlock.md) when Terraform only needs to read an existing object.

## References

- [Resource blocks](https://developer.hashicorp.com/terraform/language/resources/syntax)
- [Meta-arguments](https://developer.hashicorp.com/terraform/language/meta-arguments)
- [Import existing resources](https://developer.hashicorp.com/terraform/language/import)