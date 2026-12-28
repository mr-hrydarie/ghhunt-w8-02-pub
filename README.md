# ghhunt-w8-02-pub

Public test repository for W8-02 (F-002 variant/chain synthesis): npm CLI 12.2.3 `npm logout`
credential-in-log behavior in GitHub Actions.

All tokens in this repository and in its repository secrets are **synthetic canary strings**
(fake `ghp_...` / `github_pat_...` / base64 values with no validity anywhere). They are used only to
observe how `npm logout` writes request URLs to stderr and to the npm debug log, how GitHub Actions
masks literal values vs. registered Actions secrets, and whether the npm debug log inside the npm
cache directory is persisted by `actions/setup-node` (`cache: npm`).

Workflow: `.github/workflows/w8-02-npm-logout.yml`
- job `npm-logout-leak`: cases A-I (literal vs. Actions secret tokens, HTTP 401 vs. 200, `--loglevel=silent`, `--logs-max=0`, `github_pat_`, base64 `+/=` token), uploads npm debug logs as an artifact.
- job `default-cache-leak`: runs `npm logout` with the default cache (`~/.npm/_logs`) while `actions/setup-node` is configured with `cache: npm`.
