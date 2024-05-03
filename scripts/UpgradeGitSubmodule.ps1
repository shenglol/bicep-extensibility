$ErrorActionPreference = "Stop"

$prBaseUri = "https://dev.azure.com/msazure/One/_git/BicepMirror-Extensibility"
$ghRepoName = "bicep-extensibility"
$submodulePath = Join-Path $PSScriptRoot "../$ghRepoName" -Resolve

function ExecSafe([scriptblock] $ScriptBlock) {
    & $ScriptBlock
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
}

ExecSafe { git checkout main }
ExecSafe { git pull }
ExecSafe { git submodule update --init --recursive }
ExecSafe { git submodule update --remote --recursive }

pushd $submodulePath
$gitRef = ExecSafe { git rev-parse --short HEAD }
popd

$branchName = "bump/$gitRef"
ExecSafe { git checkout -B $branchName }
ExecSafe { git add $submodulePath }
ExecSafe { git commit -m "Upgrade to https://github.com/Azure/$ghRepoName/commit/$gitRef" }
ExecSafe { git push }
ExecSafe { git checkout main }
ExecSafe { git branch -D $branchName }

Write-Output "Click here to create the PR: $prBaseUri/pullrequestcreate?sourceRef=$branchName&targetRef=main"