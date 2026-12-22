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

variable "github_owner_id" {
  description = "Numeric GitHub id of the repo owner (appears in the OIDC sub claim)"
  type        = string
  default     = "52398643"
}

variable "github_repo_id" {
  description = "Numeric GitHub id of the repository (appears in the OIDC sub claim)"
  type        = string
  default     = "1330930367"
}
