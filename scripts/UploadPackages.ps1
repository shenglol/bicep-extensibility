<#
Prerequisites:
- latest nuget.exe somewhere on your machine
- API key to nuget.org with appropriate permissions (this is only available to Bicep team admins)

Parameters:
- PackageDirectory   - directory where the nuget packages to publish are located. This should come from
                       official build artifacts.

- NuGetPath          - directory containing the nuget tool you want to use. If not specified, PATH will 
                       be used.

- NoCredentialPrompt - Tells the script to pick up the API key from the NUGET_ORG_API_KEY environment
                       variable. If the variable is not set, the script will fail with an error.

- DryRun             - Set to true to run the script in dry run mode, which will skip the final 
                       NuGet push command.

Environment variables:
- API_KEY - This API variable can hold the API key to use for the nuget push operation. If the 
            environment variable is not set, the script will prompt for the API key.

Usage example:
  .\PublishPackages.ps1 -PackageDirectory D:\NugetUpload\drop_build_main -NuGetPath D:\NugetUpload
#>

param (
    [Parameter(Mandatory = $true)]
    [string]
    $PackageDirectory,

    [Parameter(Mandatory = $false)]
    [string]
    $NuGetPath,

    [Parameter(Mandatory = $false)]
    [switch]
    $NoCredentialPrompt,

    [Parameter(Mandatory = $false)]
    [switch]
    $DryRun
)

$ErrorActionPreference = 'Stop';

if($NoCredentialPrompt)
{
  $apiKey = $env:NUGET_ORG_API_KEY;
  if(-not $apiKey)
  {
    Write-Error "You must set the NUGET_ORG_API_KEY variable. If running in a pipeline, set the variable in the UI before starting the pipeline.";
  }

  Write-Output "Using API key from the environment variable";
}
else
{
  # there doesn't appear to be an AAD-based credential provider for nuget.org
  # we will instead prompt for the API key (the user name doesn't matter)
  $cred = Get-Credential;
  $apiKey = $cred.GetNetworkCredential().Password;

  if(-not $apiKey)
  {
    Write-Error "You must specify a NuGet.org API key in the credential prompt."
  }

  Write-Output "Using API key from the credential prompt.";
}

$nugetToolPath = 'nuget.exe';
if($NuGetPath)
{
  $nugetToolPath = Join-Path -Path $NuGetPath -ChildPath $nugetToolPath;
}

$packageSearchPath = Join-Path $PackageDirectory -ChildPath '*.nupkg';

if($DryRun)
{
  Write-Output "Skipping NuGet.exe push due to dry run mode."
}
else
{
  Write-Output "Running NuGet.exe push...";
  & $nugetToolPath push $packageSearchPath -Source nuget.org -ApiKey $apiKey -SkipDuplicate
}