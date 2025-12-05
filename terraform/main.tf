provider "aws" {
  region = "us-east-1"
}

# Local variables for configuration
locals {
  project_name = "DevOpsAs"
  # VPC CIDR block
  vpc_cidr = "10.0.0.0/16"
  public_subnets  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnets = ["10.0.101.0/24", "10.0.102.0/24"]
  api_port = 8080
}
