output "d1_database_id" {
  description = "ID de la D1 database — copiar a worker/wrangler.toml [[d1_databases]].id"
  value       = cloudflare_d1_database.cocktail_db.id
}

output "pages_url" {
  description = "URL del proyecto de Cloudflare Pages"
  value       = var.custom_domain != "" ? "https://${var.custom_domain}" : "https://${var.pages_project_name}.pages.dev"
}

output "worker_url" {
  description = "URL del Worker (una vez deployado)"
  value       = var.worker_custom_domain != "" ? "https://${var.worker_custom_domain}" : "https://${var.worker_name}.workers.dev"
}
