variable "project_id" {
  description = "The GCP project ID where APIs will be enabled and the state bucket created."
  type        = string
}

variable "region" {
  description = "GCP region for the Terraform state bucket."
  type        = string
  default     = "us-central1"
}

variable "state_bucket_force_destroy" {
  description = "Whether terraform destroy may delete the remote state bucket even if it contains objects. Keep false in production."
  type        = bool
  default     = false
}

variable "labels" {
  description = "Labels to apply to resources created by this module."
  type        = map(string)
  default     = {}
}
