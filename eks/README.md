# EKS with Terragrunt

Terraform/Terragrunt configuration for an EKS cluster with CPU and GPU node groups. It provisions a VPC (using the `terraform-aws-modules/vpc module`) and an EKS cluster (using the `terraform-aws-modules/eks` module).

## Resources Created
- Remote state: S3 bucket (name includes `TG_BUCKET_PREFIX`, account, region) with DynamoDB table `tf-locks` for state locking.
- VPC stack (`dev/vpc`): VPC, public/private subnets with Kubernetes tags, optional NAT gateways (single or per-AZ). Uses `terraform-aws-modules/vpc` and always creates a new VPC.
- EKS stack (`dev/eks`):
  - EKS cluster with public+private endpoints, KMS secret encryption.
  - Managed node groups: one GPU group (custom AMI lookup by default) and one CPU group.
  - IAM OIDC provider and IRSA role for the EBS CSI driver; addon enabled.
- Installs GPU operator (`gpu-operator`) as default and disables NIM operator (`nim-operator`) by default

## Layout
- `root.hcl` – shared Terragrunt settings (backend, providers, versions, merged inputs from account/region/env).
- `account.hcl`, `region.hcl` – base account/region locals.
- `dev/env.hcl` – environment local (dev provided; copy per env).
- `dev/vpc` – Terragrunt stack for VPC creation (uses `modules/vpc`).
- `dev/eks` – Terragrunt stack for EKS cluster (uses `modules/eks` and depends on VPC outputs; requires `existing_vpc_details`).
- `modules/vpc` – VPC module (`terraform-aws-modules/vpc`).
- `modules/eks` – EKS module (`terraform-aws-modules/eks` + IAM IRSA).

## Prerequisites

- Terraform [CLI](https://developer.hashicorp.com/terraform/downloads)
- Terragrunt
- AWS CLI configured (`aws configure`)
- AWS Account where you have permissions to create a cluster, IAM roles and networking
- `kubectl`
- AWS permissions for EKS, IAM, EC2, and VPC

> Recommended: [`mise`](https://github.com/jdx/mise) to manage terraform and terragrunt versions

## Terragrunt usage (recommended)

1) Set base configs:
- `eks/account.hcl`: `account_name`, `aws_account_id`
- `eks/region.hcl`: `aws_region`
- `eks/dev/env.hcl`: `environment` (`dev` provided)

2) Deploy VPC:
```
cd eks/dev/vpc
terragrunt init
terragrunt plan   # terragrunt apply when ready
```
Inputs you likely adjust in `eks/dev/vpc/terragrunt.hcl`: `vpc_name`, `cidr_block`, `private_subnets`, `public_subnets`, NAT settings.

3) Deploy EKS:
```
cd ../eks
terragrunt plan   # terragrunt apply when ready
```
Key inputs in `eks/dev/eks/terragrunt.hcl`
- `cluster_name`, `cluster_version`
- `existing_vpc_details` (from dependency)
- `gpu_instance_type`, `cpu_instance_type`
- `min/max/desired` counts for CPU/GPU node groups
- `*_root_disk_size_gb`, `ssh_key`, `additional_security_group_ids`, `additional_node_security_groups_rules`

4) Kubeconfig:

```
aws eks update-kubeconfig --name <cluster_name> --region <aws_region>
```

## Terraform module usage (without Terragrunt)
The EKS module requires an existing VPC:
```hcl
module "nvidia-eks" {
  source  = "git::github.com/nvidia/nvidia-terraform-modules/eks//modules/eks"
  cluster_name    = "nvidia-eks"
  cluster_version = "1.30"

  existing_vpc_details = {
    vpc_id     = "vpc-xxxx"
    subnet_ids = ["subnet-aaa", "subnet-bbb", "subnet-ccc"]
  }

  gpu_instance_type       = "g4dn.2xlarge"
  cpu_instance_type       = "t2.xlarge"
  min_gpu_nodes           = 2
  max_gpu_nodes           = 5
  desired_count_gpu_nodes = 2
  min_cpu_nodes           = 0
  max_cpu_nodes           = 2
  desired_count_cpu_nodes = 1
}
```
Use `modules/vpc` (or your own) to provision the VPC first.

## Requirements / versions

- Terraform >= 1.10
- AWS provider ~> 6.0
- Kubernetes provider >= 2.0
- terraform-aws-modules/eks/aws `~> 22.0`
- terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts `~> 6.0`
- terraform-aws-modules/vpc/aws `~> 5.0`

## Notes
- The EKS module currently requires `existing_vpc_details`; it no longer tries to create a VPC internally.
- Default AMI lookup uses the Canonical Ubuntu EKS images for the specified Kubernetes version (`ubuntu-eks/k8s_${var.cluster_version}/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*`, owner `099720109477`). Set `gpu_ami_id` to override.
