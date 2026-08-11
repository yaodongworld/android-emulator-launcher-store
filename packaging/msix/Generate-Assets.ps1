[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$projectRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$sourceLogo = Join-Path $projectRoot 'branding\app-logo.png'
$assetDirectory = Join-Path $PSScriptRoot 'Assets'
$listingAssetDirectory = Join-Path $projectRoot 'store\listing\assets'

New-Item -ItemType Directory -Path $assetDirectory -Force | Out-Null
New-Item -ItemType Directory -Path $listingAssetDirectory -Force | Out-Null

function Save-ScaledPng {
    param(
        [Parameter(Mandatory)] [System.Drawing.Image] $Source,
        [Parameter(Mandatory)] [int] $Width,
        [Parameter(Mandatory)] [int] $Height,
        [Parameter(Mandatory)] [string] $Path
    )

    $bitmap = [System.Drawing.Bitmap]::new($Width, $Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $bitmap.SetResolution(96, 96)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    try {
        $graphics.Clear([System.Drawing.Color]::Transparent)
        $graphics.CompositingMode = [System.Drawing.Drawing2D.CompositingMode]::SourceCopy
        $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
        $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
        $graphics.DrawImage($Source, 0, 0, $Width, $Height)
        $bitmap.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
    }
    finally {
        $graphics.Dispose()
        $bitmap.Dispose()
    }
}

$logo = [System.Drawing.Image]::FromFile($sourceLogo)
try {
    $scaleAssets = @{
        'StoreLogo.png' = 50
        'StoreLogo.scale-100.png' = 50
        'StoreLogo.scale-125.png' = 63
        'StoreLogo.scale-150.png' = 75
        'StoreLogo.scale-200.png' = 100
        'StoreLogo.scale-400.png' = 200
        'Square44x44Logo.png' = 44
        'Square44x44Logo.scale-100.png' = 44
        'Square44x44Logo.scale-125.png' = 55
        'Square44x44Logo.scale-150.png' = 66
        'Square44x44Logo.scale-200.png' = 88
        'Square44x44Logo.scale-400.png' = 176
        'Square150x150Logo.png' = 150
        'Square150x150Logo.scale-100.png' = 150
        'Square150x150Logo.scale-125.png' = 188
        'Square150x150Logo.scale-150.png' = 225
        'Square150x150Logo.scale-200.png' = 300
        'Square150x150Logo.scale-400.png' = 600
    }

    foreach ($entry in $scaleAssets.GetEnumerator()) {
        Save-ScaledPng -Source $logo -Width $entry.Value -Height $entry.Value `
            -Path (Join-Path $assetDirectory $entry.Key)
    }

    foreach ($targetSize in @(16, 20, 24, 30, 32, 36, 40, 48, 60, 64, 72, 80, 96, 256)) {
        Save-ScaledPng -Source $logo -Width $targetSize -Height $targetSize `
            -Path (Join-Path $assetDirectory "Square44x44Logo.targetsize-$targetSize.png")
        Save-ScaledPng -Source $logo -Width $targetSize -Height $targetSize `
            -Path (Join-Path $assetDirectory "Square44x44Logo.targetsize-$targetSize`_altform-unplated.png")
    }

    Save-ScaledPng -Source $logo -Width 300 -Height 300 `
        -Path (Join-Path $listingAssetDirectory 'AppTileIcon-300x300.png')
}
finally {
    $logo.Dispose()
}

Write-Host "Generated MSIX visual assets in $assetDirectory"
