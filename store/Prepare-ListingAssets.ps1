[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $DarkScreenshot,
    [Parameter(Mandatory)] [string] $LightScreenshot,
    [string] $DarkCrop,
    [string] $LightCrop
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$projectRoot = Split-Path -Parent $PSScriptRoot
$outputDirectory = Join-Path $projectRoot 'store\listing\assets'
New-Item -ItemType Directory -Path $outputDirectory -Force | Out-Null

function Save-StoreScreenshot {
    param(
        [Parameter(Mandatory)] [string] $SourcePath,
        [Parameter(Mandatory)] [string] $OutputPath,
        [Parameter(Mandatory)] [System.Drawing.Color] $Background,
        [string] $Crop
    )

    $source = [System.Drawing.Image]::FromFile([System.IO.Path]::GetFullPath($SourcePath))
    try {
        $sourceRectangle = [System.Drawing.Rectangle]::new(0, 0, $source.Width, $source.Height)
        if ($Crop) {
            $parts = @($Crop.Split(',') | ForEach-Object { [int]$_.Trim() })
            if ($parts.Count -ne 4) {
                throw "Crop must use the format X,Y,Width,Height. Received: $Crop"
            }

            $sourceRectangle = [System.Drawing.Rectangle]::new($parts[0], $parts[1], $parts[2], $parts[3])
            $imageBounds = [System.Drawing.Rectangle]::new(0, 0, $source.Width, $source.Height)
            if (-not $imageBounds.Contains($sourceRectangle)) {
                throw "Crop rectangle $Crop is outside the $($source.Width)x$($source.Height) source image."
            }
        }

        $width = 1366
        $height = 768
        $availableWidth = $width - 64
        $availableHeight = $height - 48
        $scale = [Math]::Min(1.0, [Math]::Min($availableWidth / $sourceRectangle.Width, $availableHeight / $sourceRectangle.Height))
        $drawWidth = [int][Math]::Round($sourceRectangle.Width * $scale)
        $drawHeight = [int][Math]::Round($sourceRectangle.Height * $scale)
        $bitmap = [System.Drawing.Bitmap]::new($width, $height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
        try {
            $graphics.Clear($Background)
            $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
            $x = [int](($width - $drawWidth) / 2)
            $y = [int](($height - $drawHeight) / 2)
            $destination = [System.Drawing.Rectangle]::new($x, $y, $drawWidth, $drawHeight)
            $graphics.DrawImage($source, $destination, $sourceRectangle, [System.Drawing.GraphicsUnit]::Pixel)
            $bitmap.Save($OutputPath, [System.Drawing.Imaging.ImageFormat]::Png)
        }
        finally {
            $graphics.Dispose()
            $bitmap.Dispose()
        }
    }
    finally {
        $source.Dispose()
    }
}

Save-StoreScreenshot -SourcePath $DarkScreenshot `
    -OutputPath (Join-Path $outputDirectory 'Screenshot-01-Dark.png') `
    -Background ([System.Drawing.Color]::FromArgb(32, 32, 32)) `
    -Crop $DarkCrop
Save-StoreScreenshot -SourcePath $LightScreenshot `
    -OutputPath (Join-Path $outputDirectory 'Screenshot-02-Light.png') `
    -Background ([System.Drawing.Color]::FromArgb(243, 243, 243)) `
    -Crop $LightCrop

Write-Host "Prepared Store screenshots in $outputDirectory"
