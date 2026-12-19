# orqestrai-infra

How I host [orqestrai](https://github.com/saculo/orqestrai): a k3s cluster run by Argo CD from
this repository. orqestrai itself knows nothing of it; `orq serve` can as well run on a laptop.

```
bootstrap/          root.yaml (applied by hand, once) and the chart it deploys: the platform's
                    Applications, the image updates, and an ApplicationSet for apps/
platform/argocd/    Argo CD itself, with KSOPS and the Image Updater
platform/config/    the OpenBao store for External Secrets, the Tailscale and GitHub logins,
                    network rules (OpenBao, External Secrets, the Tailscale operator and
                    CloudNativePG: upstream charts)
apps/<app>/         one folder per app, deployed as the Application <app> in the namespace <app>
                    (none today: orq-server runs on the sessions machine, a systemd service,
                    from the same checkout as the orq CLI)
```

- **Credentials** live in OpenBao, in the cluster. External Secrets copies each one into the
  Secret that needs it; nothing secret is in this repository.
- **Private values** (addresses, hostnames) are in `*.private.yaml` files, encrypted with
  [SOPS](https://getsops.io) and an age key: only the values under the keys in
  [`.sops.yaml`](.sops.yaml) are encrypted, the rest stays readable. Argo CD decrypts them
  with [KSOPS](https://github.com/viaduct-ai/kustomize-sops); the age private key is in the
  cluster's Secret `argocd/sops-age` and in my password manager, nowhere else.
- **New releases** of an app deploy themselves: the
  [Image Updater](https://argocd-image-updater.readthedocs.io) watches its image and commits
  each new version within the constraint to `apps/<app>/kustomization.yaml` (`imageUpdates` in
  [`bootstrap/values.yaml`](bootstrap/values.yaml)).
- **Previews**: each pull request labeled `preview`, of a repository in `previews`
  ([`bootstrap/values.yaml`](bootstrap/values.yaml)), runs the chart `previews/<repo>` with the
  PR's number and head commit, in the namespace `<repo>-pr-<number>`, on the tailnet as
  `<repo>-pr-<number>` (`tag:preview`), in the Argo CD project `previews`. Everything that runs is
  here; the PR's CI only pushes its images (`pr-<number>-<sha>`), so a change to how an app is
  deployed is a PR here, merged first. Argo CD asks GitHub every minute, as the orqestrai GitHub
  App (`secret/argocd/github-app` in OpenBao). Closing the PR or removing the label deletes it.
- **A new app** is a new folder in `apps/` (a kustomization); its image updates, if any, one
  line in `imageUpdates`.

## Working on it

```bash
git config core.hooksPath .githooks   # once: refuses a commit with a private value in plain text
sops apps/<app>/<name>.private.yaml   # edit a private file (needs the age key)
sops encrypt -i path/new.private.yaml # a new private file: no comments, SOPS leaves them readable
```

CI checks that every private file is encrypted, scans the history for secrets, and renders
the chart and Argo CD's kustomization.

The machine setup (k3s, Argo CD's first install, the age key, OpenBao's credentials) is not
here.
