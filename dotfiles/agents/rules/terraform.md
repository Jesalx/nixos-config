---
paths:
  - "**/*.tf"
  - "**/*.tfvars"
  - "**/*.tftest.hcl"
trigger: glob
globs: "**/*.tf, **/*.tfvars, **/*.tftest.hcl"
---

# Terraform Preferences

Write clear, explicit Terraform. Favour readability and safe changes over DRY.

## Structure

- Standard file split: `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`.
- `snake_case` for all names. Don't repeat the resource type in the name.
- Pin provider versions with `~>` in root modules (`version = "~> 6.0"`). In
  reusable modules, set only a minimum with `>=`, so callers can upgrade.

## Variables & Outputs

- Every variable and output needs a `description` and explicit `type`.
- Keep secrets out of state with service-managed passwords, `ephemeral` resources
  or write-only (`_wo`) arguments. `sensitive = true` only hides a value from
  output. Never hardcode credentials.
- Prefer data sources over hardcoded IDs or ARNs.

## Resources

- Use `lifecycle { prevent_destroy = true }` on stateful resources (databases, buckets).
- Only use `lifecycle { ignore_changes }` with a comment explaining why.
- Only use `depends_on` when Terraform can't infer the dependency; comment why.

## Tooling

- Code must pass `terraform fmt` and `terraform validate`.
- Run `tflint` on changed files.
