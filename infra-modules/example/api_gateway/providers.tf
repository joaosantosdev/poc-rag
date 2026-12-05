provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      ManagedBy = "terraform"
      Example   = "true"
    }
  }
}

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}
