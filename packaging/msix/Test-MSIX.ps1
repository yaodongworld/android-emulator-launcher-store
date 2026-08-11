[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $PackagePath,
    [Parameter(Mandatory)] [string] $SourceExePath
)

$ErrorActionPreference = 'Stop'
$package = [System.IO.Path]::GetFullPath($PackagePath)
$sourceExe = [System.IO.Path]::GetFullPath($SourceExePath)
$projectRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$validationRoot = [System.IO.Path]::GetFullPath((Join-Path $projectRoot 'build\msix\validation'))
$buildRoot = [System.IO.Path]::GetFullPath((Join-Path $projectRoot 'build'))

if (-not $validationRoot.StartsWith($buildRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "Refusing to use validation directory outside the build root: $validationRoot"
}
if (-not (Test-Path -LiteralPath $package)) { throw "Package not found: $package" }
if (-not (Test-Path -LiteralPath $sourceExe)) { throw "Source executable not found: $sourceExe" }

$makeAppx = Get-ChildItem -LiteralPath 'C:\Program Files (x86)\Windows Kits\10\bin' `
    -Recurse -Filter MakeAppx.exe -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -like '*\x64\MakeAppx.exe' } |
    Sort-Object FullName -Descending |
    Select-Object -First 1
if (-not $makeAppx) { throw 'MakeAppx.exe was not found.' }

if (Test-Path -LiteralPath $validationRoot) {
    Remove-Item -LiteralPath $validationRoot -Recurse -Force
}
New-Item -ItemType Directory -Path $validationRoot -Force | Out-Null
& $makeAppx.FullName unpack /p $package /d $validationRoot /o | Out-Null
if ($LASTEXITCODE -ne 0) { throw "MakeAppx unpack failed with exit code $LASTEXITCODE." }

$manifestPath = Join-Path $validationRoot 'AppxManifest.xml'
[xml]$manifest = Get-Content -Raw -LiteralPath $manifestPath
$namespace = [System.Xml.XmlNamespaceManager]::new($manifest.NameTable)
$namespace.AddNamespace('f', 'http://schemas.microsoft.com/appx/manifest/foundation/windows10')
$namespace.AddNamespace('rescap', 'http://schemas.microsoft.com/appx/manifest/foundation/windows10/restrictedcapabilities')
$identity = $manifest.SelectSingleNode('/f:Package/f:Identity', $namespace)
$application = $manifest.SelectSingleNode('/f:Package/f:Applications/f:Application', $namespace)
$fullTrust = $manifest.SelectSingleNode('/f:Package/f:Capabilities/rescap:Capability[@Name="runFullTrust"]', $namespace)

if (-not $identity) { throw 'Package Identity is missing.' }
if ($identity.ProcessorArchitecture -ne 'x64') { throw "Unexpected package architecture: $($identity.ProcessorArchitecture)" }
if (-not $application -or $application.Executable -ne 'Android Emulator Launcher.exe') { throw 'The expected desktop executable is not registered in the manifest.' }
if (-not $fullTrust) { throw 'The runFullTrust capability is missing.' }

$packagedExe = Join-Path $validationRoot 'Android Emulator Launcher.exe'
$sourceHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $sourceExe).Hash
$packagedHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $packagedExe).Hash
if ($sourceHash -ne $packagedHash) { throw 'The packaged executable does not match the supplied executable.' }

$stream = [System.IO.File]::OpenRead($packagedExe)
try {
    $reader = [System.IO.BinaryReader]::new($stream)
    $stream.Position = 0x3c
    $peOffset = $reader.ReadInt32()
    $stream.Position = $peOffset + 4
    $machine = $reader.ReadUInt16()
    if ($machine -ne 0x8664) { throw ('Executable is not x64. PE machine value: 0x{0:X4}' -f $machine) }
}
finally {
    if ($reader) { $reader.Dispose() }
    $stream.Dispose()
}

$signature = Get-AuthenticodeSignature -LiteralPath $package
[PSCustomObject]@{
    Validation = 'Passed'
    IdentityName = $identity.Name
    Publisher = $identity.Publisher
    Version = $identity.Version
    Architecture = $identity.ProcessorArchitecture
    ExecutableSHA256 = $packagedHash
    PackageSignatureStatus = $signature.Status
}
