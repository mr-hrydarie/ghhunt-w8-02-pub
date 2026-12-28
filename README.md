# ghhunt-w8-02-pub

Public test repository for W8-02 (F-002 variant/chain synthesis): npm CLI 12.2.3 `npm logout`
credential-in-log behavior in GitHub Actions.

All tokens in this repository are **synthetic canary strings** (fake `ghp_...` / `github_pat_...`
values with no validity anywhere). They are used only to observe how `npm logout` writes request
URLs to stderr and to the npm debug log, and how GitHub Actions masks literal values vs.
registered Actions secrets.
