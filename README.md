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