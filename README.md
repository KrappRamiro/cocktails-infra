# Infrastructure — OpenTofu (Cloudflare)

Provisions the Cloudflare resources needed to run the cocktail menu app. It does **not** deploy application code — that is handled separately by Wrangler (Worker) and Cloudflare Pages (frontend).

## What it creates

| Resource | Type | Purpose |
|---|---|---|
| `cocktail-db` | Cloudflare D1 (SQLite) | Database used by the Worker |
| `cocktail-app` | Cloudflare Pages project | Hosts the frontend SPA |

The Pages project is created here, but the actual frontend build is triggered by Cloudflare Pages CI (connected to the frontend repo) or via `wrangler pages deploy`.

> **Worker secrets** (`ADMIN_USER`, `ADMIN_PASSWORD`) are **not** managed by OpenTofu — the Cloudflare provider v5 dropped `cloudflare_worker_secret`. Set them with Wrangler after deploying the Worker (see [After applying](#after-applying)).

---

## Prerequisites

| Tool | Install |
|---|---|
| OpenTofu 1.6+ | [opentofu.org/docs/intro/install](https://opentofu.org/docs/intro/install/) |
| Cloudflare account | [dash.cloudflare.com](https://dash.cloudflare.com) |
| Cloudflare API token | See below |

### Creating the API token

In the Cloudflare dashboard → **My Profile → API Tokens → Create Token**.

Required permissions:
- **Account / D1 / Edit**
- **Account / Cloudflare Workers / Edit**
- **Account / Cloudflare Pages / Edit**

---

## Setup

```bash
# 1. Copy the example vars file and fill in your values
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars — never commit this file

# 2. Initialize providers
tofu init

# 3. Preview changes
tofu plan

# 4. Apply
tofu apply
```

---

## Variables

| Variable | Required | Default | Description |
|---|---|---|---|
| `cloudflare_api_token` | yes | — | API token with D1/Workers/Pages edit permissions |
| `cloudflare_account_id` | yes | — | Cloudflare Account ID (visible in the dashboard sidebar) |
| `event_name` | no | `Cumpleaños` | Event name shown in the public menu header |
| `worker_name` | no | `cocktail-worker` | Cloudflare Worker script name |
| `pages_project_name` | no | `cocktail-app` | Cloudflare Pages project name |

`cloudflare_api_token` is marked `sensitive = true` and will not appear in plan/apply output.

---

## Outputs

After `tofu apply`, three values are printed:

| Output | Description | Where to use it |
|---|---|---|
| `d1_database_id` | UUID of the D1 database | Paste into `worker/wrangler.toml` under `[[d1_databases]].database_id` |
| `worker_url` | `https://<worker_name>.workers.dev` | Set as `VITE_API_URL` in frontend production config if on a different origin |
| `pages_url` | `https://<pages_project_name>.pages.dev` | Public URL of the frontend |

---

## After applying

1. Copy `d1_database_id` into `worker/wrangler.toml`:
   ```toml
   [[d1_databases]]
   binding       = "DB"
   database_name = "cocktail-db"
   database_id   = "<paste here>"
   ```

2. Run the Worker migrations against the remote D1 (from the `worker/` repo):
   ```bash
   wrangler d1 execute cocktail-db --file=migrations/0001_schema.sql
   ```

3. Set Worker secrets (not managed by OpenTofu):
   ```bash
   wrangler secret put ADMIN_USER
   wrangler secret put ADMIN_PASSWORD
   ```

4. Deploy the Worker:
   ```bash
   wrangler deploy
   ```

5. Add the GitHub Actions secrets so CI/CD can deploy automatically on every push to `main`:
   ```bash
   gh secret set CLOUDFLARE_API_TOKEN --body "your_api_token_here"
   gh secret set CLOUDFLARE_ACCOUNT_ID --body "your_account_id_here"
   ```
   Run these from the repo root after pushing it to GitHub.

6. Deploy the frontend manually for the first time (subsequent deploys happen via CI):
   ```bash
   npm run build && wrangler pages deploy dist --project-name cocktail-app
   ```

---

## Teardown

```bash
tofu destroy
```

This deletes the D1 database (and all data), the Pages project, and the Worker secrets. The Worker script itself is not managed here — delete it separately in the Cloudflare dashboard or with `wrangler delete`.
