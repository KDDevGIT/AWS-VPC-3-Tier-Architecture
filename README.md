# AWS VPC 3-Tier Architecture
Builds a production-style 3-tier AWS VPC (web, app, db subnets) with Internet Gateway, NAT Gateway, route tables, and security groups. Provides outputs for extending with ALB, Auto Scaling, and RDS.

## Features
- VPC with DNS enabled
- 2× public web subnets, 2× private app subnets, 2× private DB subnets
- Internet Gateway + single NAT Gateway (cost‑saving)
- Route tables & associations
- Security groups for web/app/db traffic

## Prereqs
- Terraform >= 1.5
- AWS credentials configured (env vars or shared profile)

## Quick start
```bash
# (optional) set your AWS profile/region
export AWS_PROFILE=default
export AWS_REGION=us-east-1
```

## Initialize
```bash
terraform init
```

## Review plan (uses defaults)
```bash
terraform plan -out tfplan
```

## Apply
```bash
terraform apply tfplan
```

## Destroy when done
```bash
terraform destroy -auto-approve
```

## Sample terraform.tfvars
```bash
project = "3-Tier-VPC"
region = "us-west-1"
azs = ["us-west-1a", "us-west-1b"]
vpc_cidr = "10.0.0.0/16"
public_subnet_cidrs = ["10.0.0.0/24", "10.0.1.0/24"]
app_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
db_subnet_cidrs = ["10.0.20.0/24", "10.0.21.0/24"]
name_prefix = "3ta"
```