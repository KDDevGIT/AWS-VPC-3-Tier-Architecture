variable "project" {
  description = "Project Tag/Name"
  type = string
  default = "3-Tier-Architecture"
}

variable "name_prefix" {
  description = "Name prefix for resources"
  type = string
  default = "3ta"
}

variable "region" {
  description = "AWS Region"
  type = string
  default = "us-west-1"
}

variable "azs" {
  description = "List of Availability Zones"
  type = list(string)
  default = [ "us-west-1a","us-west-1b" ]
}

variable "vpc_cidr" {
  description = "VPC CIDR Block"
  type = string
  default = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDRs for Public (Web) Subnets"
  type = list(string)
  default = [ "10.0.0.0/24","10.0.1.0/24" ]
}

variable "app_subnet_cidrs" {
  description = "CIDRs for Private (App) Subnets"
  type = list(string)
  default = [ "10.0.10.0/24","10.0.11.0/24" ]
}

variable "db_subnet_cidrs" {
  description = "CIDRs for Private (DB) Subnets"
  type = list(string)
  default = [ "10.0.20.0/24","10.0.21.0/24" ]
}

variable "enable_nat_ha" {
  description = "Create one NAT per AZ, If enabled"
  type = bool
  default = false
}



