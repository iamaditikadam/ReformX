# Variables for Firebase Firestore Terraform configuration

variable "project_id" {
  description = "The GCP project ID for Firebase"
  type        = string
  default     = "recompx-18fc9"
}

variable "region" {
  description = "The GCP region for Firestore"
  type        = string
  default     = "us-central1"
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
  default     = "dev"
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "enable_deletion_protection" {
  description = "Enable deletion protection for Firestore database"
  type        = bool
  default     = false
}

variable "firestore_rules_file" {
  description = "Path to the Firestore security rules file"
  type        = string
  default     = "firestore.rules"
}
