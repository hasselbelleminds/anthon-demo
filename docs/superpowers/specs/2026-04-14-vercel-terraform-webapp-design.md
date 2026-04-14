# Vercel Deployment with Terraform — Design Spec

**Date:** 2026-04-14  
**Goal:** Learn Vercel deployment by building a minimal Next.js landing page and managing its infrastructure (project, env vars, domain) entirely through Terraform.

---

## Overview

A monorepo containing a Next.js "Hello World" styled landing page (`/app`) and Terraform configuration (`/infra`) that provisions and deploys the app to Vercel. The user already has a Vercel account.

---

## Repo Structure

```
anthon-demo/
├── app/                        # Next.js app
│   ├── src/app/
│   │   ├── page.tsx            # Styled landing page
│   │   ├── layout.tsx
│   │   └── globals.css
│   ├── package.json
│   └── next.config.ts
│
└── infra/                      # Terraform
    ├── main.tf                 # Vercel provider + resources
    ├── variables.tf            # Input variable declarations
    ├── outputs.tf              # Deployment URL, project ID
    ├── terraform.tfvars        # Actual values (gitignored)
    └── .gitignore
```

---

## App Design (`/app`)

**Stack:** Next.js 14 (App Router) + Tailwind CSS (no external UI libraries)

**Page content:**
- Large heading: "Hello, World"
- Tagline: "Deployed to Vercel with Terraform"
- Byline with author name
- Small badge displaying the value of `NEXT_PUBLIC_APP_ENV` (set by Terraform)
- Centered layout, dark background, clean typography

**No routing, no API routes, no client-side state.** Pure static output optimized by Next.js for Vercel.

**Purpose of the env var badge:** Demonstrates end-to-end that Terraform-managed environment variables are actually available inside the deployed app.

---

## Terraform Design (`/infra`)

**Provider:** `vercel/vercel` (official Vercel Terraform provider)  
**Authentication:** `VERCEL_API_TOKEN` passed via `terraform.tfvars` (gitignored)

### Resources

| Resource | Purpose |
|---|---|
| `vercel_project` | Creates the Vercel project, sets framework to `nextjs`, root dir to `app/` |
| `vercel_project_environment_variable` | Adds `NEXT_PUBLIC_APP_ENV=production` to the project |
| `vercel_deployment` | Triggers a deployment by uploading the built `/app` files directly to Vercel via the API (not via git push — this is more explicit and educational) |
| `vercel_project_domain` | Optionally attaches a custom domain (can be skipped if none available) |

### Variables (`variables.tf`)

| Variable | Description |
|---|---|
| `vercel_api_token` | Vercel personal access token (sensitive) |
| `vercel_team_id` | Optional — required if the project lives under a Vercel team |
| `project_name` | Name for the Vercel project |
| `custom_domain` | Optional — custom domain to attach |

### Outputs (`outputs.tf`)

| Output | Description |
|---|---|
| `deployment_url` | The live Vercel deployment URL |
| `project_id` | The Vercel project ID |

---

## Data Flow

1. Developer runs `npm run build` inside `/app` to produce the Next.js output
2. Developer runs `terraform init` + `terraform apply` from `/infra`
3. Terraform creates the Vercel project via API
4. Terraform sets the `NEXT_PUBLIC_APP_ENV` environment variable on the project
5. Terraform uploads the built `/app` files to Vercel via `vercel_deployment`
6. Vercel serves the deployment
7. Terraform outputs the live deployment URL
8. The deployed page renders the `NEXT_PUBLIC_APP_ENV` badge baked in at build time

---

## Gitignore

`infra/terraform.tfvars` is gitignored to prevent committing the Vercel API token. A `terraform.tfvars.example` file documents the expected variables without real values.

---

## Out of Scope

- Remote Terraform state (S3/DynamoDB) — not needed for a learning project
- CI/CD pipeline — manual `terraform apply` is sufficient for learning
- Multiple environments/workspaces
- Backend API routes or database
