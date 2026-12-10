When you write a new configuration its recommended you write your provider and terraform version in the terraform{} block in terraform.tf and configure your provider and other resources in main.tf 

# Terraform Registry :
HashiCorp maintains the TF registry where you can source public terraform **Providers** and **Modules** 

# Providers :
Plugins that allow Terraform to interact with specific platforms and services (AWS, Azure, GCP, Kubernetes, etc.) by translating Terraform configurations into API calls.

# Modules :
Reusable collections of Terraform configuration files that group related resources together, allowing you to create and manage infrastructure using reusable building blocks.

## Terraform keywords at a glance

| Keyword |  meaning |
|---|---|
| `terraform` | Settings for Terraform itself, such as which Terraform version the project supports. |
| `required_providers` | Which cloud or service plugins Terraform needs, and which versions are allowed. |
| `provider` | How Terraform is set up to work with a service, such as AWS and a chosen region. |
| `resource` | Something Terraform creates or manages, such as a server or storage bucket. |
| `data` | Information Terraform looks up about something that already exists. |
| `variable` | An input value you can change without rewriting the configuration. |
| `locals` | A name for a value or expression you reuse in the configuration. |
| `output` | A value Terraform shows after running, such as a server's address. |
| `module` | A reusable group of Terraform configuration. |
| `state` | Terraform's record of the real objects it manages. |
| `backend` | Where Terraform saves that state record. |
| `init` | Set up the project and download its required providers. |
| `plan` | Preview what Terraform would change. |
| `apply` | Make the changes shown in the plan. |
| `destroy` | Remove the objects managed by the configuration. |

### Common block and syntax names

This is a quick index, not a deep dive. Some newer block types require a newer Terraform version than the `1.2` minimum shown below.

- **Blocks:** `terraform`, `provider`, `resource`, `data`, `variable`, `locals`, `output`, `module`, `check`, `import`, `moved`, `removed`.
- **Provider and variable settings:** `required_version`, `required_providers`, `source`, `version`, `alias`, `type`, `default`, `description`, `sensitive`, `nullable`, `validation`.
- **Resource meta-arguments:** `count`, `for_each`, `provider`, `depends_on`, `lifecycle`, `provisioner` (generally avoid provisioners when a provider-native option exists).
- **Expressions:** `var.`, `local.`, `module.`, `data.`, `each.`, `count.index`; references, conditionals, `for` expressions, splat expressions (`[*]`), and functions.
- **Value types:** `string`, `number`, `bool`, `list`, `set`, `map`, `tuple`, `object`, and `null`.
- **Useful CLI commands:** `terraform fmt`, `terraform init`, `terraform validate`, `terraform plan`, `terraform apply`, `terraform destroy`, `terraform output`, `terraform state`, `terraform import`, `terraform workspace`.

--------------------------------------------------------------------
# Starting Steps
Define Infrastucture 
Initialize Workspace 
Set Cloud Provider Credentials
Create Infra
____________________________________________________________________
Pre Requirements
____________________________________________________________________
1.The Terraform CLI (1.2.0+) installed.
2.The AWS CLI installed.
3.An AWS account and associated credentials that allow you to create resources (VPC,Subnets,EC2,etc)
____________________________________________________________________

# terraform{} block 
: The terraform {} block configures Terraform itself, including which providers to install, and which version of Terraform to use to provision your infrastructure. 

Using a consistent file structure makes maintaining your Terraform projects easier, so we recommend configuring your Terraform block in a dedicated terraform.tf file.

** in terraform.tf **  -->

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.92"
    }
  }

  required_version = ">= 1.2"
}
```

# required_providers{} block 
 The required_providers{} block specifies which providers terraform will use to provision your resources 

 Set **source** and **version** arguments for each provider in the required_providers block.


```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.92"
    }
  }
}
```
# required version =
 to configure the version of terraform itself

# source 
The source argument specifies a hostname (optional), namespace, and provider name.

[hostname/]namespace/provider-name

 Hostname:      registry.terraform.io
               Terraform Registry hosting the provider.

Namespace:     hashicorp
               Provider publisher/owner.

Provider name: aws
               Name of the provider.

# Why do tutorials only show hashicorp/aws?

Because registry.terraform.io is the default hostname, so Terraform allows you to omit it.

Both are equivalent:
```hcl
    source = "hashicorp/aws"
    source = "registry.terraform.io/hashicorp/aws"
```

 
# version 

set version constraint on your provider to ensure consistent operations by avioding major version upgrades during normal operations.

# provider block 

The `provider` block configures a provider for your Terraform project. For AWS, use it to set options such as the region. Terraform uses this configuration when it creates or manages AWS resources.

```hcl
provider "aws" {
  region = "us-east-1"
}
```

The `"aws"` label must match the provider name in `required_providers`. Configure credentials separately using an AWS profile, environment variables, or an IAM role; avoid putting secret keys directly in the configuration.

# Difference between `provider` and `required_providers` blocks

These blocks solve different problems: `required_providers` declares the provider dependency, while `provider` configures an instance of that provider.

| Block | Responsibility | Typical location |
|---|---|---|
| `required_providers` | Maps a local provider name to its source address and declares an acceptable version range. Terraform uses it to install and validate the provider plugin. | Inside `terraform {}` |
| `provider` | Supplies configuration for an installed provider, such as region, endpoint, or role assumption. Resources and data sources use this configuration to make API calls. | At the root of a module |

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}
```

Here, `aws` is the module's **local provider name**,

 `hashicorp/aws` is the provider's **source address**, 

 and `~> 5.0` is a **version constraint**. 

 The constraint allows compatible 5.x releases; 
 
 `.terraform.lock.hcl` records the exact selected version and checksums for repeatable installs. 
 
 `terraform init -upgrade` can update the selection within the declared constraints.

Provider configurations are separate from provider requirements. A module can declare that it needs AWS without deciding which account or region to use. The root module supplies configurations; child modules should declare their own provider requirements and normally receive configurations from the caller.

A root module can define multiple configurations of the same provider with aliases, for example for separate regions or accounts. Resources use the default configuration unless they explicitly select an alias:

```hcl
provider "aws" {
  region = "us-east-1"
}

provider "aws" {
  alias  = "eu"
  region = "eu-west-1"
}

resource "aws_s3_bucket" "eu_logs" {
  provider = aws.eu
  bucket   = "example-eu-logs"
}
```

In production, keep credentials out of configuration and source control. Prefer the provider's standard credential chain, such as workload identity or an assumed IAM role, with permissions scoped to the deployment.

# Resource block

A `resource` block declares an infrastructure object that Terraform should manage. It describes the desired configuration; Terraform compares that configuration with its state and the remote system, then proposes and applies the changes needed to converge them. It is declarative, not an instruction to create the object immediately.

The block has a resource type and a local name:

```hcl
resource "<PROVIDER>_<TYPE>" "<LOCAL_NAME>" {
  # Resource-specific arguments
}
```

For example:

```hcl
variable "ami_id" {
  type = string
}

resource "aws_instance" "app" {
  ami           = var.ami_id
  instance_type = "t3.micro"

  tags = {
    Name = "app"
  }
}
```

Here, `aws_instance` is the resource type supplied by the AWS provider, and `app` is the local name. Together, they form the resource address `aws_instance.app`. The arguments inside the block configure the object; which arguments are required or optional depends on the provider's resource schema.

Resources expose attributes that can be referenced elsewhere. Terraform infers dependencies from these references and orders operations accordingly:

```hcl
output "app_instance_id" {
  value = aws_instance.app.id
}
```

Resource addresses also identify objects in Terraform state and plans. If a resource uses `count` or `for_each`, each instance has its own address, such as `aws_instance.app[0]` or `aws_instance.app["blue"]`. Choose stable `for_each` keys when possible; changing keys can change addresses and lead Terraform to plan replacements unless the state is migrated.

Common resource meta-arguments include:

- `count` and `for_each` to create multiple instances.
- `provider` to select a non-default provider configuration, such as an aliased configuration for another region.
- `depends_on` to declare a dependency Terraform cannot infer from an expression. Prefer direct references when possible.
- `lifecycle` to influence planning behavior, for example `create_before_destroy` or `prevent_destroy`. These settings do not replace operational safeguards or backups.

Use a `resource` block for an object Terraform should manage. Use a `data` block to read information about an object managed elsewhere; data source addresses are prefixed with `data`, for example `data.aws_ami.ubuntu`.

# Data block

A `data` block looks up information about an existing object. Terraform reads it for use in the configuration but does not manage that object.

```hcl
data "aws_region" "current" {}

output "current_region" {
  value = data.aws_region.current.name
}
```

# Variable block

A `variable` block declares an input that can be supplied when Terraform runs. Use inputs to make a configuration reusable across environments.

```hcl
variable "instance_type" {
  description = "EC2 instance size"
  type        = string
  default     = "t3.micro"
}
```

# Locals block

A `locals` block gives a name to a value or expression used more than once in a module. Unlike variables, callers do not set local values.

```hcl
locals {
  common_tags = {
    ManagedBy = "Terraform"
  }
}
```

Reference a local with `local.common_tags`.

# Output block

An `output` block exposes a value from a module, for example an ID or address created by a resource. Root-module outputs are shown after `terraform apply`; child-module outputs can be used by the calling module.

```hcl
output "app_instance_id" {
  description = "ID of the application instance"
  value       = aws_instance.app.id
}
```

# Module block

A `module` block calls a reusable Terraform module. Its arguments set that module's input variables.

```hcl
module "network" {
  source     = "./modules/network"
  cidr_block = var.vpc_cidr
}
```

Modules can be stored in the same repository or retrieved from a registry or source-control repository. A module's outputs can be referenced as `module.network.<output_name>`.

# Backend and state

State is Terraform's record of which real objects belong to the configuration. A backend determines where that state is stored; remote backends commonly support team access and state locking. Backend configuration belongs inside the `terraform` block and is initialized separately from provider configuration.

```hcl
terraform {
  backend "s3" {
    bucket = "company-terraform-state"
    key    = "production/network/terraform.tfstate"
    region = "us-east-1"
  }
}
```

This is an illustrative configuration: the bucket must already exist, and access control and locking must be set up for your Terraform version and deployment.

# Common meta-arguments

Meta-arguments control how Terraform handles resources rather than configuring a provider-specific resource property. `count` and `for_each` create multiple instances; `lifecycle` adjusts actions such as replacement or destruction.

```hcl
resource "aws_instance" "app" {
  count         = 2
  ami           = var.ami_id
  instance_type = var.instance_type
}
```

Use `for_each` instead of `count` when each instance should have a stable key. Use `depends_on` only when Terraform cannot infer a dependency from a normal resource reference.

