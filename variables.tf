variable "cloudflare_api_token" {
  description = "API token de Cloudflare con permisos: D1:Edit, Workers:Edit, Pages:Edit"
  type        = string
  sensitive   = true
}

variable "cloudflare_account_id" {
  description = "Account ID de Cloudflare (visible en el dashboard → lado derecho)"
  type        = string
}

variable "event_name" {
  description = "Nombre del evento que aparece en el menú público"
  type        = string
  default     = "Cumpleaños"
}

variable "pages_project_name" {
  description = "Nombre del proyecto de Cloudflare Pages"
  type        = string
  default     = "cocktail-app"
}

variable "worker_name" {
  description = "Nombre del script del Cloudflare Worker"
  type        = string
  default     = "cocktail-worker"
}

variable "custom_domain" {
  description = "Dominio personalizado para el frontend (ej: cocktails.krapp.dev). Dejar vacío para usar solo el dominio de Pages."
  type        = string
  default     = ""
}

variable "zone_id" {
  description = "Zone ID de Cloudflare para el dominio raíz (ej: krapp.dev). Requerido si se usa custom_domain."
  type        = string
  default     = ""
}
