variable "region" {
  description = "AWS region where the Terraform state bucket is created. Must match the region in the root backend.tf."
  type        = string
  default     = "eu-west-1"
}

variable "state_bucket_name" {
  description = "Name of the S3 bucket that stores the root Terraform state. Must match the bucket in the root backend.tf."
  type        = string
  default     = "joaoportfolio-site-terraform-state"
}

variable "project_name" {
  description = "Project name used in the Project tag."
  type        = string
  default     = "joaoportfolio-site"
}

variable "environment" {
  description = "Environment name used in the Environment tag."
  type        = string
  default     = "production"
}
