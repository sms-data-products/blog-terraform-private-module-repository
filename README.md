# Example Terraform Infrastructure Module Repository
This repository is a companion to the blog post providing guidance on how to setup a GitHub repository for private Terraform modules.

## Modules

Each module is in a separate subfolder and has its own README.md which details its function.

## Development Setup

We use **pre-commit** hooks to ensure code quality (formatting, documentation, security) and **Google Release Please** for automated versioning.

### 1. Prerequisites

You need the following tools installed globally on your machine:

* **Pre-commit**: [Installation guide](https://pre-commit.com/#installation)
* **Terraform Docs**: [Installation guide](https://terraform-docs.io/user-guide/installation/)
* **TFLint**: [Installation guide](https://github.com/terraform-linters/tflint#installation)
* **Checkov**: [Installation guide](https://www.checkov.io/2.Basics/Installing%20Checkov.html)

### 2. Setup

Run this command once to install the git hooks locally:

```bash
pre-commit install
```

Run this command to trigger a `terraform init` for each module (excluding examples):

```bash
find . -type d -name "examples" -prune -o -type f -name "main.tf" -exec dirname {} \; | sort -u | xargs -I {} terraform -chdir={} init -backend=false
```

### 3. Usage

The hooks will run automatically on every `git commit`. If a hook fails (e.g., reformatting your code or updating docs), it will block the commit.

**If a hook fails:**

1. Read the error message (it often auto-fixes the file).
2. Stage the changes: `git add .`
3. Commit again.

To run all checks manually at any time:

```bash
pre-commit run --all-files
```

------

## GitHub Repository Setup

Before the Release Please workflow can run, it needs permission to create pull requests and push tags. There are two ways to provide this: a **Personal Access Token (PAT)** or a **GitHub App**. The table below summarises the trade-offs.

| | Fine-Grained PAT | GitHub App |
|---|---|---|
| **Tied to a user account** | Yes — breaks if that person leaves | No — belongs to the org |
| **Token lifetime** | Long-lived (set expiry manually) | Short-lived (generated at runtime) |
| **Setup complexity** | Low | Moderate |
| **Recommended for** | Personal / solo repos | Team / organisation repos |

This repository is configured to use the **GitHub App** approach. The PAT approach is documented first as the simpler option for experimenting with the repo.

---

### Option A: Fine-Grained PAT (Simpler, Personal Repos)

#### 1. Create a Fine-Grained PAT

1. Go to **GitHub → Settings → Developer Settings → Personal Access Tokens → Fine-grained tokens**
2. Click **Generate new token**
3. Set the scope to **Only select repositories** and choose this repository
4. Under **Repository permissions**, set:
   - **Contents**: Read and write
   - **Pull requests**: Read and write
   - **Metadata**: Read-only (enabled automatically)
5. Generate and copy the token

#### 2. Add the Token as a Repository Secret

1. Go to your repository → **Settings → Secrets and variables → Actions**
2. Click **New repository secret**
3. Name: `RELEASE_PLEASE_TOKEN`
4. Value: paste the token you copied above

#### 3. Update the Workflow

In `.github/workflows/release-please.yml`, replace the `create-github-app-token` step and update the token reference:

```yaml
steps:
  - uses: googleapis/release-please-action@5c625bfb5d1ff62eadeeb3772007f7f66fdcf071 # v4.4.1
    with:
      token: ${{ secrets.RELEASE_PLEASE_TOKEN }}
      config-file: release-please-config.json
      manifest-file: .release-please-manifest.json
```

---

### Option B: GitHub App (Recommended for Org Repos)

The workflow generates a short-lived token at runtime using the app's credentials. The token is never stored statically.

#### 1. Create a GitHub App in the Organisation

1. Go to **Org → Settings → Developer Settings → GitHub Apps → New GitHub App**
2. Uncheck **Active** under Webhook (not required)
3. Under **Repository permissions**, set:
   - **Contents**: Read and write
   - **Pull requests**: Read and write
4. Create the app, then click **Generate a private key** — this downloads a `.pem` file
5. Go to **Install App** in the left sidebar and install it on this repository

#### 2. Add Two Repository Secrets

1. Go to your repository → **Settings → Secrets and variables → Actions**
2. Add the following secrets:

| Secret name | Value |
|---|---|
| `APP_ID` | The numeric App ID shown at the top of the App settings page |
| `APP_PRIVATE_KEY` | The full contents of the downloaded `.pem` file |

------

## Versioning & Releases

We use [Conventional Commits](https://www.conventionalcommits.org/) to automate versioning. The release process is handled by the GitHub Action [Release Please](https://github.com/googleapis/release-please).

### How Versioning Works

To trigger a release for a specific module, your commit message must follow the syntax `type(scope): message`, where the **scope** matches the folder name of the module.

- **Syntax:** `feat(folder-name): message`
- **Example:** If you edit the `s3-bucket` folder, use `feat(s3-bucket): enable encryption`.

The **prefix** (type) determines *which* number bumps, and the **scope** determines *where* it bumps.

| **Keyword** | **Meaning**     | **Version Impact** | **Example Bump** |
| ----------- | --------------- | ------------------ | ---------------- |
| **fix:**    | A bug fix       | **Patch** (x.x.1)  | 1.0.0 -> 1.0.1   |
| **feat:**   | A new feature   | **Minor** (x.1.x)  | 1.0.0 -> 1.1.0   |
| **!**       | Breaking Change | **Major** (1.x.x)  | 1.0.0 -> 2.0.0   |

### Commit Types Reference

Below is the explicit list of keywords (types) supported by our workflow.

#### Triggers a Release

- **feat:** (Feature) A new feature or functionality.
  - *Effect:* Bumps the **Middle** number (Minor).
  - *Syntax:* `feat(module name): description`
  - *Example:* `feat(s3-bucket): enable server-side encryption`
- **fix:** (Bug Fix) A bug fix.
  - *Effect:* Bumps the **Last** number (Patch).
  - *Syntax:* `fix(module name): description`
  - *Example:* `fix(vpc): correct typo in route table tag`
- **perf:** (Performance) A code change that improves performance.
  - *Effect:* Bumps the **Last** number (Patch).

#### Breaking Changes (Major Release)

Any commit type can trigger a **Major** release if you append a `!` after the type or include a footer.

- *Effect:* Bumps the **First** number (Major).
- *Syntax:* `feat(vpc)!: remove public subnets` OR `fix!: critical api change`
- *Alternative:* Include `BREAKING CHANGE:` in the commit body.

#### No Release (Ignored)

These types update the code but **do not** trigger a version bump or a release.

- **chore:** Maintenance tasks, dependency updates, or script changes.
- **docs:** Documentation only changes.
- **style:** Changes that do not affect the meaning of the code (white-space, formatting, etc).
- **refactor:** A code change that neither fixes a bug nor adds a feature.
- **test:** Adding missing tests or correcting existing tests.
- **ci:** Changes to our CI configuration files and scripts.

### Touching Multiple Modules

If your work affects multiple modules (e.g., updating `vpc` AND `s3-bucket` simultaneously), you have two options:

**Option 1**: Atomic Commit (Multiple Scopes)

You can use a single commit that lists both modules in the scope.

- **Syntax:** `feat(module1 module2): message`
- **Example:** `feat(s3-bucket vpc): add shared security tags`
- **Result:** `release-please` detects changes in **both** folders and bumps the version for both modules. The same commit message will appear in both changelogs.

**Option 2**: Split Commits (Cleaner History)

Split your changes into separate commits within the same Pull Request.

- *Commit 1:* `feat(vpc): add flow logs`
- *Commit 2:* `feat(s3-bucket): add logging bucket`
- **Result:** Each module gets a distinct, specific entry in its changelog.

Global Changes

If a change is truly global (e.g., updating root .gitignore), omit the scope.

- **Syntax:** `chore: update repository readme`
- **Result:** This usually does not trigger a module version bump.

### The Release Workflow

1. Merge your Pull Request to `main`.
2. The bot detects the change and creates/updates a **Release PR** (e.g., "chore: release vpc 1.1.0").
3. When you are ready to ship, merge that Release PR.
4. The bot creates the Git Tag and GitHub Release automatically.

### Adding a New Module

If you add a new folder (e.g., `rds`), you must manually add it to:

1. `release-please-config.json`
2. `.release-please-manifest.json` (set version to `0.0.0`)
