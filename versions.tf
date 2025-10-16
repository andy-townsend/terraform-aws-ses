terraform {
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      version               = ">= 4.37.0"
      configuration_aliases = [aws, aws.networking, aws.legacy-dns]
    }
  }
  required_version = "~> 1.1.7"
}