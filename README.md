# Dev containers

Ready-made dev containers for infrastructure work, for Intel/AMD and ARM machines. They contain tools only: no personal settings, credentials or customer details.

## Use one in a project

Copy the `.devcontainer` folder from a starter into your repo, open the repo in VS Code and choose **Reopen in Container**. You need Docker and the [Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers).

| Starter | Use it when |
|---|---|
| [azure-iac](starters/azure-iac/.devcontainer/devcontainer.json) | You want the prebuilt image. Quick to open and updated weekly |
| [azure-iac-standalone](starters/azure-iac-standalone/.devcontainer/devcontainer.json) | You don't want to depend on this repo. Builds on your machine from Microsoft's image, without Trivy, Checkov or Packer |

## Images

**`ghcr.io/smarbar/devcontainers/azure-iac`**: Azure CLI, Bicep, Terraform, TFLint, Packer, Trivy, Checkov, GitHub CLI and Git, on Ubuntu 24.04.

| Tag | Meaning |
|---|---|
| `1` | Latest tested build. Tools update weekly; the number goes up if something is removed or changed in a breaking way |
| `1-20261223.4` | One exact build that isn't changed. Use this form when you need the same tools every time |

## Logins

The `azure-iac` starter keeps `az` and `gh` logins in Docker volumes, one set per project, so they survive a rebuild. Remove a project's volumes to clear them.

## Add your own setup

Keep personal config out of project repos. Set `dotfiles.repository` in your VS Code user settings and it's applied to every dev container you open.

## Just the tools

Add Trivy, Checkov and Packer to any Debian or Ubuntu dev container:

```json
"features": {
  "ghcr.io/smarbar/devcontainers/features/iac-tools:1": {}
}
```

Set `trivyVersion`, `checkovVersion` or `packerVersion` to choose a version, or `"none"` to skip a tool.

## Working on this repo

`scripts/build.sh azure-iac` builds the image and runs its tests. It needs Docker and the [dev container CLI](https://github.com/devcontainers/cli).

- **CI** builds and tests both architectures on every pull request, and publishes from `main` and every Monday. A failed test stops publishing.
- **Changing a feature:** raise `version` in its `devcontainer-feature.json`, or the change won't be published.
- **Tool versions** are the option defaults in that file. Renovate opens the update PRs once its GitHub app is installed.
- **GitHub pauses scheduled builds** after 60 days without activity in a public repo. Re-enable them from the Actions tab.

## Licence

[MIT](LICENSE) for the files in this repo. The tools inside the images keep their own licences.
