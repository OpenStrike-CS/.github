# .github

Organization-wide defaults for OpenStrike CS.

- `profile/README.md` renders on the organization's public page.
- `CONTRIBUTING.md` and `CODE_OF_CONDUCT.md` are inherited by every repo
  that does not define its own.
- `.github/ISSUE_TEMPLATE/` and `PULL_REQUEST_TEMPLATE.md` likewise.
- `.github/workflows/identity-gate.yml` is a reusable workflow. Every
  repo calls it.
- `scripts/identity-gate.sh` is what that workflow runs. It also runs
  locally: `./scripts/identity-gate.sh <base-ref>`.
