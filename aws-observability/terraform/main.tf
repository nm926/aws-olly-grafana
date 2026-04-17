# filepath: terraform/main.tf
terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket = "terraform-state-observability"
    key    = "observability/terraform.tfstate"
    region = var.aws_region
  }
}

provider "aws" {
  region = var.aws_region
}

# Enable AWS managed features
provider "aws" {
  alias  = "us_gov"
  region = var.aws_region
}

# Terraform data sources
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}
data "aws_availability_zones" "available" {}

# Local values
locals {
  account_id    = data.aws_caller_identity.current.account_id
  current_region = data.aws_region.current.name
  tags = {
    Environment = var.environment
    Project     = "aws-observability"
    ManagedBy   = "terraform"
  }
}