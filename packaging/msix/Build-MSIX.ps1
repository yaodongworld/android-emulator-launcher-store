[CmdletBinding()]
param(
    [string] $Configuration = 'Release',
    [string] $Version = '1.1.0.0',
    [string] $IdentityFile,
    [Parameter(Mandatory)] [string] $ExePath
)

$ErrorActionPreference = 'Stop'
if ([string]::IsNullOrWhiteSpace($IdentityFile)) {
    $IdentityFile = Join-Path $PSScriptRoot 'StoreIdentity.json'
}
$projectRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$manifestTemplate = Join-Path $PSScriptRoot 'AppxManifest.template.xml'
$assetDirectory = Join-Path $PSScriptRoot 'Assets'
$sourceExe = [System.IO.Path]::GetFullPath($ExePath)
$buildRoot = Join-Path $projectRoot 'build\msix'
$stagingDirectory = Join-Path $buildRoot 'staging'
$deliveryDirectory = Join-Path $projectRoot "Delivery\Store\v$($Version.Substring(0, $Version.LastIndexOf('.')))"
$outputPackage = Join-Path $deliveryDirectory "Android.Emulator.Launcher_$($Version)_x64.msix"

if ($Version -notmatch '^\d+\.\d+\.\d+\.\d+$') {
    throw 'MSIX Version must contain four numeric components, for example 1.1.0.0.'
}
if (-not (Test-Path -LiteralPath $IdentityFile)) {
    throw "Store identity file not found: $IdentityFile. Copy StoreIdentity.example.json to StoreIdentity.json and use the exact values from Partner Center > Product management > Product identity."
}
if (-not (Test-Path -LiteralPath $sourceExe)) {
    throw "Release executable not found: $sourceExe. Build the C++ Release target first."
}
if (-not (Test-Path -LiteralPath $assetDirectory)) {
    throw "MSIX assets not found. Run Generate-Assets.ps1 first."
}

$identity = Get-Content -Raw -LiteralPath $IdentityFile | ConvertFrom-Json
foreach ($field in @('Name', 'Publisher', 'PublisherDisplayName')) {
    $value = [string]$identity.$field
    if ([string]::IsNullOrWhiteSpace($value) -or $value.StartsWith('COPY_')) {
        throw "Store identity field '$field' is missing or still contains a placeholder."
    }
}

$makeAppx = Get-ChildItem -LiteralPath 'C:\Program Files (x86)\Windows Kits\10\bin' `
    -Recurse -Filter MakeAppx.exe -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -like '*\x64\MakeAppx.exe' } |
    Sort-Object FullName -Descending |
    Select-Object -First 1
if (-not $makeAppx) {
    throw 'MakeAppx.exe was not found. Install the Windows 10/11 SDK.'
}

$resolvedStaging = [System.IO.Path]::GetFullPath($stagingDirectory)
$resolvedBuildRoot = [System.IO.Path]::GetFullPath($buildRoot)
if (-not $resolvedStaging.StartsWith($resolvedBuildRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "Refusing to clear staging directory outside the MSIX build root: $resolvedStaging"
}
if (Test-Path -LiteralPath $resolvedStaging) {
    Remove-Item -LiteralPath $resolvedStaging -Recurse -Force
}
New-Item -ItemType Directory -Path $resolvedStaging -Force | Out-Null
New-Item -ItemType Directory -Path $deliveryDirectory -Force | Out-Null

Copy-Item -LiteralPath $sourceExe -Destination (Join-Path $resolvedStaging 'Android Emulator Launcher.exe')
Copy-Item -LiteralPath $assetDirectory -Destination (Join-Path $resolvedStaging 'Assets') -Recurse

function Escape-Xml([string] $Value) {
    return [System.Security.SecurityElement]::Escape($Value)
}

$manifest = Get-Content -Raw -LiteralPath $manifestTemplate
$manifest = $manifest.Replace('{{PACKAGE_NAME}}', (Escape-Xml ([string]$identity.Name)))
$manifest = $manifest.Replace('{{PUBLISHER}}', (Escape-Xml ([string]$identity.Publisher)))
$manifest = $manifest.Replace('{{PUBLISHER_DISPLAY_NAME}}', (Escape-Xml ([string]$identity.PublisherDisplayName)))
$manifest = $manifest.Replace('{{VERSION}}', $Version)
$manifestPath = Join-Path $resolvedStaging 'AppxManifest.xml'
[System.IO.File]::WriteAllText($manifestPath, $manifest, [System.Text.UTF8Encoding]::new($false))

if (Test-Path -LiteralPath $outputPackage) {
    Remove-Item -LiteralPath $outputPackage -Force
}
& $makeAppx.FullName pack /d $resolvedStaging /p $outputPackage /o
if ($LASTEXITCODE -ne 0) {
    throw "MakeAppx failed with exit code $LASTEXITCODE."
}

$package = Get-Item -LiteralPath $outputPackage
$hash = Get-FileHash -Algorithm SHA256 -LiteralPath $outputPackage
$exe = Get-Item -LiteralPath $sourceExe
$expectedExecutableVersion = (($Version.Split('.')[0..2]) -join '.')
if ($exe.VersionInfo.FileVersion -ne $expectedExecutableVersion) {
    throw "Executable version '$($exe.VersionInfo.FileVersion)' does not match package version '$Version'."
}

$validator = Join-Path $PSScriptRoot 'Test-MSIX.ps1'
& $validator -PackagePath $outputPackage -SourceExePath $sourceExe

[PSCustomObject]@{
    Package = $package.FullName
    PackageSizeBytes = $package.Length
    PackageVersion = $Version
    ExecutableVersion = $exe.VersionInfo.FileVersion
    Architecture = 'x64'
    Signed = $false
    SHA256 = $hash.Hash
}
