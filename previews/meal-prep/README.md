# meal-prep previews

One release of this chart per meal-prep pull request labeled `preview`, in the namespace
`meal-prep-pr-<n>`, on the tailnet as `meal-prep-pr-<n>`. The ApplicationSet
(`bootstrap/templates/previews.yaml`) sets `pr`, `sha` (the PR's head commit) and `host`.

Everything that runs is here; meal-prep only builds and pushes its images,
`ghcr.io/saculo/meal-prep-<app>:pr-<n>-<sha>` (`include "image" (list . "<app>")`). A meal-prep
change to how it is deployed (a new app, a new variable) needs a PR here, merged first: every
preview runs this repository's main.

- `namespace.yaml`: the namespace, its quota and default limits.
- `postgres.yaml`: an empty Postgres; the connection is in the Secret `db-app`.
- `web.yaml`: on the tailnet. For now a placeholder that answers every path, `/version` too,
  with the PR's head commit, so verify can wait until the preview serves it. The apps replace it:
  a file per app with its Deployment, Service and ConfigMap.
