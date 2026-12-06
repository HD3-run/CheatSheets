When you write a new configuration its recommended you write your provider and terraform version in the terraform{} block in terraform.tf and configure your provider and other resources in main.tf 

# Terraform Registry :
HashiCorp maintains the TF registry where you can source public terraform **Providers** and **Modules** 

# Providers :
Plugins that allow Terraform to interact with specific platforms and services (AWS, Azure, GCP, Kubernetes, etc.) by translating Terraform configurations into API calls.

# Modules :
Reusable collections of Terraform configuration files that group related resources together, allowing you to create and manage infrastructure using reusable building blocks.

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

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.92"
    }
  }

  required_version = ">= 1.2"
}

# required_providers{} block 
 The required_providers{} block specifies which providers terraform will use to provision your resources 

 Set **source** and **version** arguments for each provider in the required_providers block.


 required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.92"
    }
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
source = "hashicorp/aws"
source = "registry.terraform.io/hashicorp/aws"

 
# version 

set version constraint on your provider to ensure consistent operations by avioding major version upgrades during normal operations.

# provider block 

# resource block 
defi- 

The resource block has two things , first the resource type and then the resource name together they form a unique resource address--

     resource "aws_instance" "app_serv" 
             (resource type) (res..name)

     aws_instance.app_serv <--uniq resource addr 

You can refer a resource in other parts of your configuration using the resource addr , same goes for data sources . 

(data source addr are prefixed with "data" eg . data.aws_ami.ubuntu)

