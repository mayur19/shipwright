# CI security

- **Least privilege:** the workflow sets `permissions: contents: read` at the top.
  Only the `changes` job adds `pull-requests: read` (paths-filter lists PR files
  through the API). Any job that needs more (e.g. commenting on PRs) declares it
  itself.
- **No secrets in PR CI.** Tests run against emulators, local stacks and fakes.
  Workflows triggered by `pull_request` from forks don't receive secrets anyway, and
  a design that needs them invites leaks.
- **Never `pull_request_target` + checkout of PR code.** That combination runs
  untrusted code with write tokens and secrets.
- **Secrets, when a release workflow needs them,** live in GitHub Actions secrets,
  preferably scoped to an *environment* with protection rules, or come from OIDC
  (keyless federation to a cloud provider). Never in the YAML, never echoed.
- **Pinning:** templates pin each action to a major tag (`@v7`). For stricter
  supply-chain safety, pin to the full commit SHA with the tag in a comment and let
  Dependabot bump it. Ask the user which they prefer; the major tag is the default.
- **Untrusted inputs:** never interpolate PR titles, branch names or file names
  directly into `run:` scripts with `${{ }}`; pass them through `env:` and quote them.
  The paths-filter `*_files` outputs are attacker-influenced on PRs.
- **Dependabot** for `github-actions` keeps pinned versions from rotting.
