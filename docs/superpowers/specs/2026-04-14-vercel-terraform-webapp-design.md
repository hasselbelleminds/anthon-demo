# Vercel Deployment with Terraform — Design Spec

**Date:** 2026-04-14  
**Goal:** Learn Vercel deployment by building a minimal Next.js landing page and managing its infrastructure (project, env vars, domain) entirely through Terraform.

---

## Overview

A monorepo containing a Next.js "Hello World" styled landing page (`/app`) and Terraform configuration (`/infra`) that provisions Vercel infrastructure. Terraform owns project config, environment variables, and domain settings. Deployments are handled by Vercel's native GitHub integration — push to `main` → Vercel auto-builds and deploys. The user already has a Vercel account.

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
| `vercel_project` | Creates the Vercel project, sets framework to `nextjs`, root dir to `app/`, links to GitHub repo for git-driven deployments |
| `vercel_project_environment_variable` | Adds `NEXT_PUBLIC_APP_ENV=production` to the project |
| `vercel_project_domain` | Optionally attaches a custom domain (can be skipped if none available) |

No `vercel_deployment` resource. Vercel handles deployments automatically when code is pushed to the linked GitHub repo.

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
| `project_id` | The Vercel project ID |
| `project_url` | The auto-assigned Vercel project URL (e.g., `<project>.vercel.app`) |

---

## Data Flow

1. Developer runs `terraform init` + `terraform apply` from `/infra`
2. Terraform creates the Vercel project, links it to the GitHub repo, and sets env vars
3. Terraform outputs the project URL
4. Developer pushes code to `main` on GitHub
5. Vercel detects the push, builds the Next.js app, and deploys it automatically
6. The live app reads `NEXT_PUBLIC_APP_ENV` (set by Terraform) and renders the badge

Terraform is only re-run when infrastructure changes (env vars, domain, project settings). It is never used to trigger deployments.

---

## Gitignore

`infra/terraform.tfvars` is gitignored to prevent committing the Vercel API token. A `terraform.tfvars.example` file documents the expected variables without real values.

---

## Out of Scope

- Remote Terraform state (S3/DynamoDB) — not needed for a learning project
- CI/CD pipeline — manual `terraform apply` is sufficient for learning
- Multiple environments/workspaces
- Backend API routes or database
