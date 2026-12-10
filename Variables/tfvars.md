# Terraform variable definition files

A `.tfvars` file supplies values to `variable` blocks. It does not declare variables; those declarations belong in the root module's `.tf` configuration.

Given this declaration:

```hcl
variable "instance_type" {
  type    = string
  default = "t3.micro"
}
```

An HCL-format variable file can assign its value:

```hcl
instance_type = "t3.small"
```

## Automatically loaded filenames

Terraform automatically loads these files from the root module directory:

- `terraform.tfvars`
- `terraform.tfvars.json`
- Files ending in `.auto.tfvars`
- Files ending in `.auto.tfvars.json`

For example, `production.auto.tfvars` loads automatically. A file named `production.tfvars` does **not** load automatically; pass it explicitly with `-var-file`.

The `.tfvars` format uses HCL assignment syntax. A `.tfvars.json` file uses a JSON object whose keys are variable names:

```json
{
  "instance_type": "t3.small",
  "enable_monitoring": true
}
```

## Selecting environment values

For an explicit deployment, pass the environment's file on the command line:

```shell
terraform plan -var-file="environments/production.tfvars"
terraform apply -var-file="environments/production.tfvars"
```

For automated runs, explicitly select the intended variable file in the pipeline rather than depending on whichever auto-loaded files happen to be present. Keep environment files consistent with the root module's declared variables.

## Variable precedence

For local CLI runs, when the same root variable receives more than one value, the higher-precedence source wins. The precedence is, from highest to lowest:

1. `-var` and `-var-file` options on the command line (when a variable appears more than once, later command-line options take precedence).
2. `*.auto.tfvars` and `*.auto.tfvars.json`, in lexical filename order.
3. `terraform.tfvars.json`.
4. `terraform.tfvars`.
5. Environment variables named `TF_VAR_<name>`.
6. The variable block's `default`.

HCP Terraform workspace and variable-set values also participate at the highest precedence layer; consult its workspace variable documentation when running remotely.

If several auto-loaded files assign the same variable, the lexically later filename wins. This can make a change in file naming alter a deployment; avoid relying on accidental ordering.

## Secrets and version control

Treat variable files as configuration, not as a secure secret store. A password in a `.tfvars` file can be copied into Terraform state or a saved plan even if its variable is marked `sensitive`.

- Do not commit files containing credentials or secret values.
- Use CI/CD secret storage or a cloud secret-management system to inject sensitive values.
- Prefer short-lived workload credentials for provider authentication instead of static access keys.
- Mark secret variables `sensitive = true` to reduce accidental display, but separately secure state, plans, logs, and artifacts.
- Keep non-sensitive environment values in version control when that improves review and reproducibility.

## Other ways to set values

For one-off overrides, use `-var`:

```shell
terraform plan -var="instance_type=t3.small"
```

For environment-based automation, Terraform recognizes `TF_VAR_instance_type`. Avoid placing secrets directly in command arguments, which may be recorded in shell history or process information.

## References

- [Input variables](https://developer.hashicorp.com/terraform/language/values/variables)
- [Variable definition precedence](https://developer.hashicorp.com/terraform/language/values/variables#variable-definition-precedence)
- [Variable block guide](../Blocks/variableBlock.md)
