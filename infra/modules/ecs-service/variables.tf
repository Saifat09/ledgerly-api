variable "name" {
  type = string
}

variable "environment" {
  type = string
}

variable "image" {
  type        = string
  description = "Image reference pinned by digest"
}

variable "app_version" {
  type = string
}

variable "cpu" {
  type    = number
  default = 256
}

variable "memory" {
  type    = number
  default = 512
}

variable "desired_count" {
  type    = number
  default = 1
}

variable "max_count" {
  type    = number
  default = 2

  validation {
    condition     = var.max_count >= 1
    error_message = "max_count must be at least 1."
  }
}

variable "container_port" {
  type    = number
  default = 8000
}

variable "health_path" {
  type    = string
  default = "/health"
}

variable "cluster_arn" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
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
  type        = string
  description = "Customer-managed KMS key that encrypts the service's logs"
}
