variable "environment" {
  type        = string
  description = "Deployment environment"

  validation {
    condition     = contains(["staging", "production"], var.environment)
    error_message = "environment must be staging or production."
  }
}

variable "aws_region" {
  type    = string
  default = "eu-west-1"
}

variable "image" {
  type        = string
  description = "Container image pinned by digest, never by a mutable tag such as :latest"

  validation {
    condition     = can(regex("@sha256:[a-f0-9]{64}$", var.image))
    error_message = "image must be pinned by sha256 digest (build once, promote by digest)."
  }
}

variable "app_version" {
  type        = string
  description = "Release tag (e.g. v1.0.0) recorded on the task for traceability"
}

variable "cluster_arn" {
  type = string
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "Private subnets, one per Availability Zone"

  validation {
    condition     = length(var.private_subnet_ids) >= 2
    error_message = "use at least two subnets in different Availability Zones."
  }
}

variable "security_group_ids" {
  type = list(string)
}

variable "target_group_arn" {
  type = string
}

variable "execution_role_arn" {
  type = string
}

variable "task_role_arn" {
  type = string
}

variable "kms_key_arn" {
  type = string
}
