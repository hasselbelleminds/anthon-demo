output "project_id" {
  description = "The Vercel project ID."
  value       = vercel_project.main.id
}

output "project_url" {
  description = "The auto-assigned Vercel deployment URL."
  value       = "https://${vercel_project.main.name}.vercel.app"
}
