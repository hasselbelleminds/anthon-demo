terraform {
  required_version = ">= 1.0"

  required_providers {
    vercel = {
      source  = "vercel/vercel"
      version = "~> 2.0"
    }
  }
}

provider "vercel" {
  api_token = var.vercel_api_token
  # team is optional — only set it when vercel_team_id is non-empty
  team = var.vercel_team_id != "" ? var.vercel_team_id : null
}

resource "vercel_project" "main" {
  name      = var.project_name
  framework = "nextjs"

  # The app lives in the /app subdirectory of the monorepo
  root_directory = "app"

  git_repository = {
    type = "github"
    repo = "${var.github_owner}/${var.github_repo}"
  }
}

resource "vercel_project_environment_variable" "app_env" {
  project_id = vercel_project.main.id
  key        = "NEXT_PUBLIC_APP_ENV"
  value      = "production"
  # Apply to all deployment targets
  target     = ["production", "preview", "development"]
}

# Optional custom domain — only created when custom_domain variable is non-empty
resource "vercel_project_domain" "custom" {
  count      = var.custom_domain != "" ? 1 : 0
  project_id = vercel_project.main.id
  domain     = var.custom_domain
}
