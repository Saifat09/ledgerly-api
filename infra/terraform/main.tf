# infra/terraform/main.tf
# One root configuration builds every environment. Only the small, reviewed files
# in env/ and backend/ differ, so staging and production cannot drift apart by hand.
#
#   terraform init -backend-config=backend/staging.s3.tfbackend
#   terraform plan -var-file=env/staging.tfvars -var="image=<registry>/ledgerly-api@sha256:<digest>"

terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Partial configuration: bucket, key and region come from backend/<env>.s3.tfbackend,
  # so each environment has its own encrypted, locked state file.
  backend "s3" {}
}

provider "aws" {
  region = var.aws_region

  # Every resource this configuration creates carries owner and cost tags, which
  # feed per-team cost reporting (FinOps) without anyone remembering to add them.
  default_tags {
    tags = {
      owner       = "team-payments"
      cost_centre = "product"
      environment = var.environment
      service     = "ledgerly-api"
      managed_by  = "terraform"
    }
  }
}

module "api_service" {
  source = "../modules/ecs-service"

  name        = "ledgerly-api"
  environment = var.environment
  image       = var.image # immutable digest, validated in variables.tf
  app_version = var.app_version

  cpu           = 512
  memory        = 1024
  desired_count = var.environment == "production" ? 3 : 1
  max_count     = var.environment == "production" ? 12 : 2

  cluster_arn        = var.cluster_arn
  subnet_ids         = var.private_subnet_ids
  security_group_ids = var.security_group_ids
  target_group_arn   = var.target_group_arn
  execution_role_arn = var.execution_role_arn
  task_role_arn      = var.task_role_arn
  kms_key_arn        = var.kms_key_arn

  health_path = "/health"
}

output "service_name" {
  value = module.api_service.service_name
}
