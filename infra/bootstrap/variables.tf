variable "region" {
  type    = string
  default = "ap-southeast-2"
}

variable "project" {
  type    = string
  default = "media-pipeline"
}

variable "github_repo" {
  description = "owner/repo allowed to assume the GitHub roles"
  type        = string
  default     = "mahelalakshang/MediaEditor"
}

variable "create_oidc_provider" {
  description = "Set false if the account already has the GitHub OIDC provider (only one is allowed per account)"
  type        = bool
  default     = true
}
