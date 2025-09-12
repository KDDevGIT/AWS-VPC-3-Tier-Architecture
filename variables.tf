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

