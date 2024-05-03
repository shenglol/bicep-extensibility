# BicepMirror-Extensibility

This repo exists to manage the official build for https://github.com/Azure/bicep-extensibility

## Triggering an official build

### Automatic
1. Clone the repo, and run the following PowerShell script in the repo root:
    ```powershell
    ./scripts/UpgradeGitSubmodule.ps1
    ```
1. Click the link in the script output to create the PR.

### Manual
1. Clone this repo
1. First time after cloning, you may need to run `git submodule update --init --recursive `to pull down the submodule from the Bicep repo on GitHub.
1. Run `git submodule update --remote --recursive` to update the git submodule
1. Stage, commit and push the changes to a branch
1. Submit a PR to merge this branch into `main`
1. Once the PR has been merged, the official build will run against the submodule commit updated to

## Uploading official build nuget packages to nuget.org
1. Clone this repo
1. Run `scripts/UploadPackages.ps1` in a PowerShell window, providing the required arguments as documented in the script