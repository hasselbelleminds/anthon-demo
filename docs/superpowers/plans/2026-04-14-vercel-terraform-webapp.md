# Vercel + Terraform Webapp Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a minimal Next.js landing page and provision its Vercel infrastructure (project, env vars, optional domain) via Terraform, with Vercel's GitHub integration handling all deployments.

**Architecture:** Monorepo with `/app` (Next.js 14 App Router) and `/infra` (Terraform using the `vercel/vercel` provider). Terraform creates the Vercel project and links it to the GitHub repo so that every push to `main` triggers a Vercel build automatically. Terraform never triggers deployments itself.

**Tech Stack:** Next.js 14, Tailwind CSS, TypeScript, Terraform ~> 1.0, Vercel Terraform provider `vercel/vercel` ~> 2.0

---

## File Map

| File | Responsibility |
|---|---|
| `app/src/app/page.tsx` | Landing page UI — heading, tagline, byline, env badge |
| `app/src/app/layout.tsx` | Root HTML shell, metadata, Tailwind font setup |
| `app/src/app/globals.css` | Tailwind directives only |
| `app/next.config.ts` | Minimal Next.js config |
| `.gitignore` | Root gitignore — node_modules, .next, .terraform, *.tfvars |
| `infra/main.tf` | Vercel provider config + `vercel_project` + `vercel_project_environment_variable` + optional `vercel_project_domain` |
| `infra/variables.tf` | All input variable declarations |
| `infra/outputs.tf` | `project_id` and `project_url` outputs |
| `infra/terraform.tfvars.example` | Example values file (committed, no secrets) |
| `infra/.gitignore` | Gitignore `terraform.tfvars`, `.terraform/`, `*.tfstate*` |

---

## Task 1: Bootstrap Next.js App

**Files:**
- Create: `app/` (via `create-next-app`)

- [ ] **Step 1: Scaffold the app**

```bash
npx create-next-app@14 app \
  --typescript \
  --tailwind \
  --eslint \
  --app \
  --src-dir \
  --no-import-alias \
  --use-npm
```

Expected output ends with: `Success! Created app`

- [ ] **Step 2: Verify it builds**

```bash
cd app && npm run build
```

Expected: build completes with no errors, outputs `.next/` directory.

- [ ] **Step 3: Commit**

```bash
cd ..
git add app/
git commit -m "feat: scaffold Next.js 14 app with Tailwind"
```

---

## Task 2: Build the Landing Page

**Files:**
- Modify: `app/src/app/layout.tsx`
- Modify: `app/src/app/globals.css`
- Modify: `app/src/app/page.tsx`

- [ ] **Step 1: Replace `globals.css` with Tailwind directives only**

Full content of `app/src/app/globals.css`:

```css
@tailwind base;
@tailwind components;
@tailwind utilities;
```

- [ ] **Step 2: Replace `layout.tsx`**

Full content of `app/src/app/layout.tsx`:

```tsx
import type { Metadata } from "next";
import { Inter } from "next/font/google";
import "./globals.css";

const inter = Inter({ subsets: ["latin"] });

export const metadata: Metadata = {
  title: "Hello, World",
  description: "Deployed to Vercel with Terraform",
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body className={inter.className}>{children}</body>
    </html>
  );
}
```

- [ ] **Step 3: Replace `page.tsx` with the landing page**

Full content of `app/src/app/page.tsx`:

```tsx
export default function Home() {
  const env = process.env.NEXT_PUBLIC_APP_ENV ?? "local";

  return (
    <main className="min-h-screen bg-gray-950 flex flex-col items-center justify-center gap-6 px-4">
      <h1 className="text-6xl font-bold text-white tracking-tight">
        Hello, World
      </h1>
      <p className="text-xl text-gray-400">
        Deployed to Vercel with Terraform
      </p>
      <p className="text-sm text-gray-600">Anthon Hassel</p>
      <span className="mt-2 inline-block rounded-full bg-emerald-900/60 px-3 py-1 text-xs font-medium text-emerald-300 ring-1 ring-emerald-700">
        {env}
      </span>
    </main>
  );
}
```

- [ ] **Step 4: Verify the build still passes**

```bash
cd app && npm run build
```

Expected: clean build, no TypeScript or Tailwind errors.

- [ ] **Step 5: Commit**

```bash
cd ..
git add app/src/app/
git commit -m "feat: add Hello World landing page with env badge"
```

---

## Task 3: Root Gitignore

**Files:**
- Create: `.gitignore`

- [ ] **Step 1: Create root `.gitignore`**

Full content of `.gitignore`:

```gitignore
# Next.js
app/.next/
app/node_modules/
app/out/

# Terraform
**/.terraform/
*.tfstate
*.tfstate.*
*.tfvars
!*.tfvars.example

# OS
.DS_Store
```

- [ ] **Step 2: Commit**

```bash
git add .gitignore
git commit -m "chore: add root gitignore"
```

---

## Task 4: Terraform Directory and Infra Gitignore

**Files:**
- Create: `infra/.gitignore`

- [ ] **Step 1: Create `infra/` and its `.gitignore`**

```bash
mkdir -p infra
```

Full content of `infra/.gitignore`:

```gitignore
.terraform/
.terraform.lock.hcl
*.tfstate
*.tfstate.*
terraform.tfvars
```

- [ ] **Step 2: Commit**

```bash
git add infra/
git commit -m "chore: init infra directory with gitignore"
```

---

## Task 5: Terraform Variables

**Files:**
- Create: `infra/variables.tf`
- Create: `infra/terraform.tfvars.example`

- [ ] **Step 1: Write `infra/variables.tf`**

Full content:

```hcl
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
```

- [ ] **Step 2: Write `infra/terraform.tfvars.example`**

Full content:

```hcl
# Copy this file to terraform.tfvars and fill in real values.
# terraform.tfvars is gitignored — never commit it.

vercel_api_token = "your-vercel-api-token-here"
vercel_team_id   = ""                    # leave empty for personal accounts
project_name     = "anthon-demo"
github_owner     = "your-github-username"
github_repo      = "anthon-demo"
custom_domain    = ""                    # e.g. "demo.yourdomain.com", or leave empty
```

- [ ] **Step 3: Commit**

```bash
git add infra/variables.tf infra/terraform.tfvars.example
git commit -m "feat(infra): add Terraform variable declarations and example tfvars"
```

---

## Task 6: Terraform Main — Vercel Project and Env Var

**Files:**
- Create: `infra/main.tf`

- [ ] **Step 1: Write `infra/main.tf`**

Full content:

```hcl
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
```

- [ ] **Step 2: Commit**

```bash
git add infra/main.tf
git commit -m "feat(infra): add Vercel project, env var, and optional domain resources"
```

---

## Task 7: Terraform Outputs

**Files:**
- Create: `infra/outputs.tf`

- [ ] **Step 1: Write `infra/outputs.tf`**

Full content:

```hcl
output "project_id" {
  description = "The Vercel project ID."
  value       = vercel_project.main.id
}

output "project_url" {
  description = "The auto-assigned Vercel deployment URL."
  value       = "https://${vercel_project.main.name}.vercel.app"
}
```

- [ ] **Step 2: Commit**

```bash
git add infra/outputs.tf
git commit -m "feat(infra): add Terraform outputs for project ID and URL"
```

---

## Task 8: Initialize and Validate Terraform

**Files:** none (validation only)

> **Before this task:** Copy `infra/terraform.tfvars.example` to `infra/terraform.tfvars` and fill in your real values:
> - `vercel_api_token` — from https://vercel.com/account/tokens
> - `github_owner` — your GitHub username
> - `github_repo` — `anthon-demo`
> - `project_name` — any unique name, e.g. `anthon-demo`

- [ ] **Step 1: Initialize the Terraform working directory**

```bash
cd infra && terraform init
```

Expected: provider `vercel/vercel` is downloaded, output ends with:
```
Terraform has been successfully initialized!
```

- [ ] **Step 2: Validate configuration syntax**

```bash
terraform validate
```

Expected:
```
Success! The configuration is valid.
```

- [ ] **Step 3: Preview what Terraform will create**

```bash
terraform plan
```

Expected: plan shows 2 resources to add (`vercel_project.main` and `vercel_project_environment_variable.app_env`), 0 to change, 0 to destroy. If `custom_domain` is set, 3 resources.

---

## Task 9: Apply and Deploy

- [ ] **Step 1: Apply the Terraform configuration**

```bash
cd infra && terraform apply
```

Type `yes` when prompted. Expected output ends with:
```
Apply complete! Resources: 2 added, 0 changed, 0 destroyed.

Outputs:
project_id  = "prj_xxxxxxxxxxxx"
project_url = "https://anthon-demo.vercel.app"
```

- [ ] **Step 2: Push code to GitHub to trigger the first deployment**

```bash
cd ..
git remote add origin https://github.com/<your-github-owner>/anthon-demo.git
git push -u origin main
```

Expected: push succeeds. Vercel detects the push and starts a build automatically.

- [ ] **Step 3: Verify the deployment in Vercel dashboard**

Open https://vercel.com/dashboard, find your project, and confirm the deployment is running or complete. Check the deployment logs for any build errors.

- [ ] **Step 4: Open the live URL**

Open the `project_url` output from Step 1 in a browser. Expected:
- Dark page with "Hello, World" heading
- "Deployed to Vercel with Terraform" tagline
- "Anthon Hassel" byline
- Green `production` badge (populated from `NEXT_PUBLIC_APP_ENV`)
