# Dev containers

A ready-made dev container for Azure infrastructure work, for Intel/AMD and ARM machines. It contains tools only: no personal settings, credentials or customer details.

## Use it in a project

Copy the `.devcontainer` folder from a starter into your repo, open the repo in VS Code and choose **Reopen in Container**. You need Docker and the [Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers).

| Starter | Use it when |
|---|---|
| [azure](starters/azure/.devcontainer/devcontainer.json) | You want everything ready to go. Prebuilt and updated weekly. The first download is large, about 7 GB on disk |
| [azure-standalone](starters/azure-standalone/.devcontainer/devcontainer.json) | You want something smaller, or no link to this repo. Builds on your machine from Microsoft's image, with Azure CLI, Bicep, Terraform, TFLint and GitHub CLI |

## The image

`ghcr.io/smarbar/devcontainers/azure`, on Ubuntu 24.04:

- **Azure:** Azure CLI, Bicep
- **Infrastructure as code:** Terraform, terraform-docs, TFLint, Packer, Trivy, Checkov
- **Secrets:** 1Password CLI
- **Kubernetes:** kubectl, Helm, kubelogin (Entra ID sign-in for AKS), Cilium CLI, Hubble, k9s, kubecolor
- **PowerShell 7**, with these modules:
  - Azure: Az, Az.ResourceGraph, Az.Tools.Predictor, GuestConfiguration
  - Testing and docs: Pester, PSScriptAnalyzer, PSDocs.Azure
  - PSRule, PSRule.Monitor, and the rules for Azure, Azure DevOps, CAF, GitHub and Kubernetes
  - Data: dbatools, ImportExcel
- **Source control:** Git, GitHub CLI

The VS Code terminal opens in PowerShell. Set `terminal.integrated.defaultProfile.linux` to `bash` in your project to change that. kubectl supports clusters one minor version either side of its own.

| Tag | Meaning |
|---|---|
| `1` | Latest tested build. Tools update weekly; the number goes up if something is removed or changed in a breaking way |
| `1-20261223.4` | One exact build that isn't changed. Use this form when you need the same tools every time |

## Logins

The `azure` starter keeps `az`, Az PowerShell and `gh` logins, and the Kubernetes config, in Docker volumes. Each project has its own set, so they survive a rebuild and never mix. Remove a project's volumes to clear them.

For the 1Password CLI, the starter has an optional block that passes in a service account token from your machine, so you don't have to sign in.

## Add your own setup

Keep personal config out of project repos. Set `dotfiles.repository` in your VS Code user settings and it's applied to every dev container you open.

## Just the features

Add Trivy, Checkov and Packer to any Debian or Ubuntu dev container:

```json
"features": {
  "ghcr.io/smarbar/devcontainers/features/iac-tools:1": {}
}
```

Set `trivyVersion`, `checkovVersion` or `packerVersion` to choose a version, or `"none"` to skip a tool.

For the Kubernetes tools, use `ghcr.io/smarbar/devcontainers/features/k8s-tools:1`, which has the same kind of options.

To add PowerShell modules, and fail the build if one can't be installed:

```json
"features": {
  "ghcr.io/devcontainers/features/powershell:2": {},
  "ghcr.io/smarbar/devcontainers/features/powershell-modules:1": {
    "modules": "Az,Pester@5.9.1"
  }
}
```

## Working on this repo

`scripts/build.sh azure` builds the image and runs its tests. It needs Docker and the [dev container CLI](https://github.com/devcontainers/cli).

- **CI** builds and tests both architectures on every pull request, and publishes from `main` and every Monday. A failed test stops publishing.
- **Adding an image:** create `images/<name>`, add it to the `image` list in the workflow, and add a starter.
- **Changing a feature:** raise `version` in its `devcontainer-feature.json`, or the change won't be published. Renovate does this in its own PRs. After merging one, let it rebase any others for the same feature before you merge them, so each gets its own version.
- **Trivy, Checkov and Packer versions** are the option defaults in `iac-tools`, and the Kubernetes ones are in `k8s-tools`. Renovate opens the update PRs, at least 7 days after each release.
- **Vulnerabilities:** each publish sends Trivy's fixable high and critical findings to the repo's Security tab, under Code scanning. Kernel headers (`linux-libc-dev`) are left out there, but counted in the build's summary.
- **GitHub pauses scheduled builds** after 60 days without activity in a public repo. Re-enable them from the Actions tab.

## Licence

[MIT](LICENSE) for the files in this repo. The tools inside the images keep their own licences.
