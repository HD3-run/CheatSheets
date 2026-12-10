# Production-oriented AWS web stack

This example ties the Terraform concepts in this repository to one practical architecture. It is an educational reference, not a drop-in service: replace example account IDs, DNS names, CIDRs, versions, sizing, and policies with values reviewed for your organization.

**Code only:** no infrastructure has been created. Do not run `terraform apply` from this folder unless you intentionally want to provision and pay for these resources.

## Architecture

```text
Route 53 public DNS
        |
Internet -- HTTPS --> Application Load Balancer (public subnets, 2-3 AZs)
                             |
                             v
                  EC2 Auto Scaling group (private app subnets)
                     |                    |
                     | PostgreSQL         +-- HTTPS egress via per-AZ NAT
                     v
              RDS PostgreSQL (private DB subnets, no internet route)
```

The network is a reusable child module. The root module owns the ALB, EC2 application tier, database, DNS record, and their security rules. The example uses an existing public Route 53 hosted zone; it does not create or take ownership of a domain.

## Read the implementation in this order

1. [`versions.tf`](./versions.tf) and [`providers.tf`](./providers.tf): CLI/provider constraints, S3 backend declaration, account guard, and default tags.
2. [`variables.tf`](./variables.tf), [`locals.tf`](./locals.tf), and [`environments/`](./environments/): typed inputs, validation, derived names, and per-environment values.
3. [`network.tf`](./network.tf) and [`modules/network/`](./modules/network/): a child module, AZ selection, calculated CIDRs, VPC, IGW, subnets, route tables, per-AZ NAT, and NACLs.
4. [`security.tf`](./security.tf): security-group boundaries and least-privilege app/DB ports.
5. [`dns-alb.tf`](./dns-alb.tf): data lookup for an existing Route 53 zone, ACM DNS validation, HTTPS listener, HTTP redirect, and DNS alias.
6. [`compute.tf`](./compute.tf) and [`user_data.sh.tftpl`](./user_data.sh.tftpl): AMI data source, IAM role/instance profile, IMDSv2, launch template, ASG, scaling policy, and a deliberately simple web server.
7. [`database.tf`](./database.tf) and [`outputs.tf`](./outputs.tf): private encrypted PostgreSQL, managed master secret, production backups/deletion safeguards, and useful non-secret outputs.
8. [`backend/`](./backend/) and the [state guides](../../State/state.md): environment-specific S3 keys, lock files, migration, access control, and recovery.
9. Follow the [walkthrough commands](#walkthrough-commands), inspect the plan, and stop. This repository does not run an apply.

## CIDR plan

Each environment receives a non-overlapping `/16` VPC CIDR from an organization-wide IPAM plan. The network module divides it into `/20` subnets using `cidrsubnet(vpc_cidr, 4, netnum)`. The ordered `availability_zone_ids` input assigns each AZ a stable index; preserve its order because that index determines the subnet CIDR.

| Tier | Net numbers | Example for `10.40.0.0/16` |
|---|---:|---|
| Public (ALB and NAT) | 0-2 | `10.40.0.0/20`, `10.40.16.0/20`, `10.40.32.0/20` |
| Private application | 4-6 | `10.40.64.0/20`, `10.40.80.0/20`, `10.40.96.0/20` |
| Private database | 8-10 | `10.40.128.0/20`, `10.40.144.0/20`, `10.40.160.0/20` |

Two AZs are used for the example environment and three for production. The sample AZ IDs are for `us-east-1`; replace them with IDs available in the chosen account and region. The gaps leave room for future subnet tiers. Check all VPC, VPN, peering, and on-premises ranges before allocating an environment CIDR; this configuration validates the `/16` size but cannot detect overlaps elsewhere in your organization.

Do not reorder or casually expand the AZ list after creation: the subnet CIDRs are calculated from each AZ's list index. Treat an AZ/CIDR redesign as a network migration, not a harmless variable edit.

## Traffic controls

| Flow | Security group control | Network ACL control |
|---|---|---|
| Internet to ALB | ALB allows TCP 80/443; port 80 redirects to HTTPS. | Public subnet allows TCP 80/443 and ephemeral return traffic. |
| ALB to EC2 | App SG allows TCP 80 only from the ALB SG; ALB egress targets the app SG. | Public/app subnet ACLs allow TCP 80 within the VPC. |
| EC2 to PostgreSQL | App egress and DB ingress allow TCP 5432 only between the app and DB SGs. | App/DB ACLs allow TCP 5432 within the VPC and ephemeral response traffic. |
| EC2 to public HTTPS | App SG permits TCP 443 egress; the route table sends it through the same-AZ NAT. | App/public ACLs permit TCP 443 and ephemeral return traffic. |

NACLs are stateless, so return traffic needs explicit rules. Their VPC-wide CIDR rules are intentionally coarse; security groups provide the narrower workload identity controls. If you change ports or add protocols, review both directions of the NACL flow.

## Production safeguards in the example

- ALB and EC2 are in public and private subnets respectively; EC2 has no public IP and no inbound SSH rule.
- Security groups are the primary stateful, workload-aware controls. Network ACLs are stateless subnet controls with explicit response-port rules.
- Each AZ has its own NAT gateway and private app route for availability. This is more resilient but costs more than sharing one NAT gateway.
- RDS is private, encrypted, Multi-AZ in production, backed up, and configured to manage its master password in AWS Secrets Manager.
- Production enables RDS and ALB deletion protection. The examples do not put credentials in `.tfvars`.
- The AWS provider restricts operations to the expected account ID. Provider credentials must come from an approved AWS credential chain or role.
- EC2 uses IMDSv2, encrypted root storage, and an SSM instance role; it has no inbound SSH rule. The sample bootstraps Nginx with user data and is not a substitute for a reviewed, immutable application image.
- The AMI data source tracks Amazon Linux 2023's regional "latest" parameter so the data-source pattern is visible. For controlled production releases, pin an approved AMI and roll it out through a reviewed image pipeline.

This is not a complete security accreditation. Add organization-specific controls such as WAF, VPC/ALB/RDS logging and alerting, egress filtering, KMS key policies, image patching, and application-level database users before using a real service. The RDS-managed master secret is not granted to the EC2 role; create a separate least-privilege application database user and secret for a real app.

## State and environment files

The root configuration uses an S3 backend with S3-native lock files. The S3 bucket must be provisioned **separately** (typically by a platform/bootstrap stack) with versioning, encryption, public access blocked, least-privilege IAM, and audit logging. A stack cannot create the backend bucket that it itself needs in order to initialize.

1. Copy `backend/dev.hcl.example` or `backend/prod.hcl.example` to a private, ignored `.hcl` file and set the real bucket name.
2. Copy the matching `environments/*.tfvars.example` file to a private `.tfvars` file and set the correct account, domain, available AZ IDs, and approved PostgreSQL 16.x version. If changing the PostgreSQL major version, update the parameter-group family and verify its TLS parameter support.
3. Keep the environment's backend key unique. Never plan two independent roots against the same key.
4. Commit `.terraform.lock.hcl` after initialization; do not commit `.terraform/`, state, plans, credentials, or secret-bearing variable files.

Backend configuration and provider credentials are separate. Backend arguments are static and cannot use Terraform variables; AWS authentication should use the standard credential chain, such as an OIDC-assumed role in CI.

Pair each backend file with its matching variable file (`dev` with `dev`, `prod` with `prod`). Prefer a separate checkout or CI working directory for each environment. If intentionally reusing a directory with a different backend key, `terraform init -reconfigure` selects that key without migrating state; do not use `-migrate-state` unless moving the same environment's state is intended.

The production variable file requires a unique `final_snapshot_identifier`. Use a new identifier for each approved database deletion; a previous final snapshot with the same name can prevent a later deletion.

## Walkthrough commands

Run these only after reviewing the prerequisites and supplying real, authorized configuration. `plan` reads AWS APIs and state but does not create the proposed resources. It may still reveal sensitive information in its output or saved plan file.

```shell
terraform fmt -check -recursive
terraform init -backend-config=backend/dev.hcl
terraform validate
terraform plan -var-file=environments/dev.tfvars -out=tfplan
terraform show tfplan
```

This walkthrough intentionally stops before `apply`. Review a plan in an isolated account before any real deployment. If a team later adopts this stack, require a protected approval step, serialize applies per state, and protect the saved plan artifact.

## Cost and teardown warning

This design can create billable resources immediately after apply:

- NAT gateways incur hourly and data-processing charges even when application traffic is low; one per AZ multiplies the hourly cost.
- ALB, EC2 instances, public IPv4 addresses, Multi-AZ RDS, storage, backups/snapshots, and data transfer can also incur charges.
- `terraform destroy` is not a guarantee that every cost or artifact disappears. Production deletion protection intentionally blocks some deletes; a failed destroy can leave resources running; RDS final snapshots and S3 state history are retained; data-transfer costs already incurred remain.
- The state bucket and hosted zone are external prerequisites and are not destroyed by this stack. DNS records managed here are separate from the hosted zone itself.

Before any real teardown, review a destroy plan, confirm backups and retention requirements, disable protection only through an approved change, check for failed or orphaned resources, and verify billing afterward. Never use a production destroy as a cost-control shortcut.

## Follow the concepts

- [`terraform`, provider, variable, data, resource, and module blocks](../../Blocks)
- [`.tfvars` and variable precedence](../../Variables/tfvars.md)
- [State and backends](../../State/state.md) · [storage](../../State/state-storage.md) · [locking](../../State/state-locking.md) · [recovery](../../State/state-recovery.md)
- [`init`](../../Commands/init/init.md) · [`plan`](../../Commands/plan/plan.md) · [`apply`](../../Commands/apply/apply.md)
