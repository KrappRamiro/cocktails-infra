terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
  }
}

provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

data "cloudflare_zone" "root" {
  count = (var.custom_domain != "" || var.worker_custom_domain != "") ? 1 : 0
  filter = {
    account_id = var.cloudflare_account_id
    name       = var.zone_name
  }
}

# ─────────────────────────────────────────────────────────────
# D1 Database
# ─────────────────────────────────────────────────────────────

resource "cloudflare_d1_database" "cocktail_db" {
  account_id = var.cloudflare_account_id
  name       = "cocktail-db"
  read_replication = {
    mode = "disabled"
  }
}

# ─────────────────────────────────────────────────────────────
# Cloudflare Pages (frontend)
# ─────────────────────────────────────────────────────────────

resource "cloudflare_pages_project" "frontend" {
  account_id        = var.cloudflare_account_id
  name              = var.pages_project_name
  production_branch = "main"

  build_config = {
    build_command   = "npm run build"
    destination_dir = "dist"
    root_dir        = "frontend"
  }

  deployment_configs = {
    production = {
      fail_open = false
      env_vars = {
        VITE_EVENT_NAME = {
          type  = "plain_text"
          value = var.event_name
        }
        VITE_API_URL = {
          type  = "plain_text"
          value = var.worker_custom_domain != "" ? "https://${var.worker_custom_domain}" : "https://${var.worker_name}.workers.dev"
        }
      }
    }
    preview = {
      fail_open = false
    }
  }
}

# ─────────────────────────────────────────────────────────────
# Custom domain (optional)
# ─────────────────────────────────────────────────────────────

resource "cloudflare_dns_record" "frontend" {
  count   = var.custom_domain != "" ? 1 : 0
  zone_id = data.cloudflare_zone.root[0].id
  name    = "cocktails"
  type    = "CNAME"
  content = cloudflare_pages_project.frontend.subdomain
  proxied = true
  ttl     = 1
}

resource "cloudflare_pages_domain" "frontend" {
  count        = var.custom_domain != "" ? 1 : 0
  account_id   = var.cloudflare_account_id
  project_name = cloudflare_pages_project.frontend.name
  name         = var.custom_domain
}

# ─────────────────────────────────────────────────────────────
# Worker Secrets
# ─────────────────────────────────────────────────────────────
# cloudflare_worker_secret was removed in provider v5.
# Set secrets via wrangler instead:
#   wrangler secret put ADMIN_USER
#   wrangler secret put ADMIN_PASSWORD
