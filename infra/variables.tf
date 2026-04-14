variable "vercel_api_token" {
  description = "Vercel personal access token. Generate at https://vercel.com/account/tokens"
  type        = string
  sensitive   = true
}

variable "vercel_team_id" {
  description = "Vercel team ID (slug or ID). Leave empty string if using a personal account."
  type        = string
  default     = ""
}

variable "project_name" {
  description = "Name of the Vercel project (must be unique within your account/team)."
  type        = string
}

variable "github_owner" {
  description = "GitHub username or org that owns the repository (e.g. 'anthonhassel')."
  type        = string
}

variable "github_repo" {
  description = "GitHub repository name without the owner prefix (e.g. 'anthon-demo')."
  type        = string
}

variable "custom_domain" {
  description = "Custom domain to attach to the project. Leave empty string to skip."
  type        = string
  default     = ""
}
