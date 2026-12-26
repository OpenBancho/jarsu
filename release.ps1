<#
Builds the two Windows downloads of jarsu into publish\:

  win-x64-jarsu.zip            without the anti-cheat, for servers with CLIENT_MODE=nonstrict
  win-x64-jarsu-anticheat.zip  with OpenWatcher (anticheat.dll), for servers with CLIENT_MODE=strict

The anti-cheat build needs the private repositories OpenWatcher and signing next to this one.
Without them only the first file is built. Nothing is uploaded.

  .\release.ps1 -Signer yourname                  both; asks for the password of your certificate
  .\release.ps1 -Only normal                      only the one without the anti-cheat
  .\release.ps1 -Only anticheat -Signer yourname  only the one with it
#>
param(
    [ValidateSet('both', 'normal', 'anticheat')] [string] $Only = 'both',
    [string] $OpenWatcher = (Join-Path $PSScriptRoot '..\OpenWatcher'),
    [string] $Signing = (Join-Path $PSScriptRoot '..\signing'),
    [string] $Signer,
    [securestring] $Password,
    [string] $Output = (Join-Path $PSScriptRoot 'publish')
)

$ErrorActionPreference = 'Stop'

function Invoke-Dotnet {
    & dotnet @args
    if ($LASTEXITCODE -ne 0) { throw "dotnet $($args[0]) failed." }
}

function Publish-Client([string] $name, [bool] $strict) {
    $folder = Join-Path $Output $name
    # Files of an earlier build must not end up in the download.
    if (Test-Path $folder) { Remove-Item $folder -Recurse -Force }

    # Separate intermediate files: the two builds compile the same sources differently.
    Invoke-Dotnet publish (Join-Path $PSScriptRoot 'osu.Desktop') -c Release -r win-x64 --self-contained true `
        "-p:StrictClient=$($strict.ToString().ToLowerInvariant())" --artifacts-path (Join-Path $Output "build\$name") -o $folder -v quiet -nologo | Out-Host

    return $folder
}

function Compress-Client([string] $folder) {
    $zip = "$folder.zip"
    if (Test-Path $zip) { Remove-Item $zip }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::CreateFromDirectory($folder, $zip)
    Write-Host "Written: $zip"
}

New-Item -ItemType Directory -Force $Output | Out-Null
$Output = (Resolve-Path $Output).Path

if ($Only -ne 'anticheat') {
    $folder = Publish-Client 'win-x64-jarsu' $false
    if (Test-Path (Join-Path $folder 'anticheat.dll')) { throw 'The normal build contains anticheat.dll.' }
    Compress-Client $folder
}

if ($Only -ne 'normal') {
    # Checked before the long build. An unsigned build, or one without the secret, starts but can never log in.
    $secret = Join-Path $Signing 'secret.key'
    $missing = @((Join-Path $OpenWatcher 'anticheat.csproj'), $secret, (Join-Path $Signing 'sign-release.ps1')) | Where-Object { -not (Test-Path $_) }
    if ($missing) { throw "The anti-cheat build was not made. Missing: $($missing -join ', ')" }

    $folder = Publish-Client 'win-x64-jarsu-anticheat' $true
    $module = Join-Path $Output 'build\openwatcher'
    Invoke-Dotnet build (Join-Path $OpenWatcher 'anticheat.csproj') -c Release "-p:BuildSecretFile=$((Resolve-Path $secret).Path)" -o $module -v quiet -nologo
    Copy-Item (Join-Path $module 'anticheat.dll') $folder

    # Also writes the checksums the anti-cheat server needs, next to the folder.
    & (Join-Path $Signing 'sign-release.ps1') -TargetDir $folder -Name $Signer -Password $Password

    # The same certificates the client accepts, so a build it would reject is never packed.
    $source = Get-Content (Join-Path $PSScriptRoot 'osu.Game\Security\AuthenticodeValidator.cs') -Raw
    $allowed = [regex]::Matches($source, '"([0-9A-F]{40})"') | ForEach-Object { $_.Groups[1].Value }

    foreach ($file in 'osu!.exe', 'anticheat.dll') {
        $signature = Get-AuthenticodeSignature (Join-Path $folder $file)
        if (-not $signature.SignerCertificate -or $signature.SignerCertificate.Thumbprint -notin $allowed -or $signature.Status -in 'HashMismatch', 'NotSigned') {
            throw "$file is not signed with the OpenBancho certificate (status: $($signature.Status))."
        }
    }

    Compress-Client $folder
}
