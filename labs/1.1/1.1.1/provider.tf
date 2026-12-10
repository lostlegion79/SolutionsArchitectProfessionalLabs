terraform {
  required_version = ">= 1.5.7"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket       = "shadowknight-lab-bucket-states"
    key          = "sap-c02/domain-1/task-1.1/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
  }
}

provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      Project     = "SAP-C02"
      Environment = "sandbox"
      ManagedBy   = "terraform"
    }
  }
}