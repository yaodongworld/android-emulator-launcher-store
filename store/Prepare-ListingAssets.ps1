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
$logoPath = Join-Path $projectRoot 'branding\app-logo.png'
New-Item -ItemType Directory -Path $outputDirectory -Force | Out-Null

function New-RoundedPath([System.Drawing.RectangleF] $Rectangle, [float] $Radius) {
    $diameter = $Radius * 2
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddArc($Rectangle.X, $Rectangle.Y, $diameter, $diameter, 180, 90)
    $path.AddArc($Rectangle.Right - $diameter, $Rectangle.Y, $diameter, $diameter, 270, 90)
    $path.AddArc($Rectangle.Right - $diameter, $Rectangle.Bottom - $diameter, $diameter, $diameter, 0, 90)
    $path.AddArc($Rectangle.X, $Rectangle.Bottom - $diameter, $diameter, $diameter, 90, 90)
    $path.CloseFigure()
    return $path
}

function Get-SourceRectangle([System.Drawing.Image] $Source, [string] $Crop) {
    $rectangle = [System.Drawing.Rectangle]::new(0, 0, $Source.Width, $Source.Height)
    if (-not $Crop) { return $rectangle }
    $parts = @($Crop.Split(',') | ForEach-Object { [int]$_.Trim() })
    if ($parts.Count -ne 4) { throw "Crop must use X,Y,Width,Height. Received: $Crop" }
    $rectangle = [System.Drawing.Rectangle]::new($parts[0], $parts[1], $parts[2], $parts[3])
    if (-not ([System.Drawing.Rectangle]::new(0, 0, $Source.Width, $Source.Height)).Contains($rectangle)) {
        throw "Crop rectangle $Crop is outside the source image."
    }
    return $rectangle
}

function Draw-Pill(
    [System.Drawing.Graphics] $Graphics,
    [string] $Text,
    [float] $X,
    [float] $Y,
    [bool] $Dark,
    [System.Drawing.Font] $Font) {
    $size = $Graphics.MeasureString($Text, $Font)
    $rectangle = [System.Drawing.RectangleF]::new($X, $Y, $size.Width + 48, 54)
    $path = New-RoundedPath $rectangle 27
    $fill = [System.Drawing.SolidBrush]::new($(if ($Dark) {
        [System.Drawing.Color]::FromArgb(40, 255, 255, 255)
    } else {
        [System.Drawing.Color]::FromArgb(24, 87, 49, 173)
    }))
    $textBrush = [System.Drawing.SolidBrush]::new($(if ($Dark) {
        [System.Drawing.Color]::FromArgb(236, 236, 244)
    } else {
        [System.Drawing.Color]::FromArgb(55, 32, 92)
    }))
    try {
        $Graphics.FillPath($fill, $path)
        $Graphics.DrawString($Text, $Font, $textBrush, $X + 24, $Y + 13)
    } finally {
        $fill.Dispose(); $textBrush.Dispose(); $path.Dispose()
    }
}

function Save-StoreScreenshot(
    [string] $SourcePath,
    [string] $OutputPath,
    [bool] $Dark,
    [string] $Headline,
    [string] $Description,
    [string[]] $Features,
    [string] $Crop) {
    $source = [System.Drawing.Image]::FromFile([System.IO.Path]::GetFullPath($SourcePath))
    $logo = [System.Drawing.Image]::FromFile($logoPath)
    try {
        $sourceRectangle = Get-SourceRectangle $source $Crop
        # DWM captures include a narrow outside frame around rounded windows.
        # Trim it before composition so no black edge or square corner leaks
        # into Store artwork.
        $frameTrim = 3
        $sourceRectangle = [System.Drawing.Rectangle]::new(
            $sourceRectangle.X + $frameTrim,
            $sourceRectangle.Y + $frameTrim,
            $sourceRectangle.Width - ($frameTrim * 2),
            $sourceRectangle.Height - ($frameTrim * 2))
        $width = 1920; $height = 1080
        $bitmap = [System.Drawing.Bitmap]::new($width, $height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $bitmap.SetResolution(96, 96)
        $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
        try {
            $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
            $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
            $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
            $graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit

            $startColor = if ($Dark) { [System.Drawing.Color]::FromArgb(10, 11, 20) } else { [System.Drawing.Color]::FromArgb(250, 249, 255) }
            $endColor = if ($Dark) { [System.Drawing.Color]::FromArgb(48, 22, 69) } else { [System.Drawing.Color]::FromArgb(232, 225, 250) }
            $background = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
                [System.Drawing.Point]::new(0, 0), [System.Drawing.Point]::new($width, $height), $startColor, $endColor)
            try { $graphics.FillRectangle($background, 0, 0, $width, $height) } finally { $background.Dispose() }

            $glow = [System.Drawing.SolidBrush]::new($(if ($Dark) {
                [System.Drawing.Color]::FromArgb(38, 145, 72, 255)
            } else {
                [System.Drawing.Color]::FromArgb(42, 121, 70, 220)
            }))
            try {
                $graphics.FillEllipse($glow, -180, 610, 780, 780)
                $graphics.FillEllipse($glow, 1450, -260, 640, 640)
            } finally { $glow.Dispose() }

            $graphics.DrawImage($logo, [System.Drawing.Rectangle]::new(112, 106, 76, 76))
            $brandFont = [System.Drawing.Font]::new('Segoe UI', 20, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
            $headlineFont = [System.Drawing.Font]::new('Segoe UI', 54, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
            $descriptionFont = [System.Drawing.Font]::new('Segoe UI', 25, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
            $featureFont = [System.Drawing.Font]::new('Segoe UI', 18, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
            $primary = [System.Drawing.SolidBrush]::new($(if ($Dark) { [System.Drawing.Color]::White } else { [System.Drawing.Color]::FromArgb(28, 20, 38) }))
            $secondary = [System.Drawing.SolidBrush]::new($(if ($Dark) {
                [System.Drawing.Color]::FromArgb(205, 205, 218)
            } else {
                [System.Drawing.Color]::FromArgb(75, 64, 90)
            }))
            try {
                $graphics.DrawString('ANDROID EMULATOR LAUNCHER', $brandFont, $secondary, 210, 131)
                $graphics.DrawString($Headline, $headlineFont, $primary, [System.Drawing.RectangleF]::new(112, 246, 530, 220))
                $graphics.DrawString($Description, $descriptionFont, $secondary, [System.Drawing.RectangleF]::new(112, 492, 510, 130))
                $featureY = 665
                foreach ($feature in $Features) {
                    Draw-Pill $graphics $feature 112 $featureY $Dark $featureFont
                    $featureY += 70
                }
            } finally {
                $brandFont.Dispose(); $headlineFont.Dispose(); $descriptionFont.Dispose(); $featureFont.Dispose()
                $primary.Dispose(); $secondary.Dispose()
            }

            $windowWidth = 1120
            $windowHeight = [int][Math]::Round($sourceRectangle.Height * ($windowWidth / $sourceRectangle.Width))
            $windowX = 715
            $windowY = [int](($height - $windowHeight) / 2)
            for ($step = 26; $step -ge 4; $step -= 4) {
                $shadow = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb([Math]::Max(3, 34 - $step), 0, 0, 0))
                $shadowRectangle = [System.Drawing.RectangleF]::new($windowX - $step / 2, $windowY + $step / 2, $windowWidth + $step, $windowHeight + $step)
                $shadowPath = New-RoundedPath $shadowRectangle 18
                try { $graphics.FillPath($shadow, $shadowPath) } finally { $shadow.Dispose(); $shadowPath.Dispose() }
            }

            $destination = [System.Drawing.Rectangle]::new($windowX, $windowY, $windowWidth, $windowHeight)
            $windowPath = New-RoundedPath ([System.Drawing.RectangleF]::new(
                $destination.X, $destination.Y, $destination.Width, $destination.Height)) 14
            $graphicsState = $graphics.Save()
            try {
                $graphics.SetClip($windowPath)
                $graphics.DrawImage($source, $destination, $sourceRectangle, [System.Drawing.GraphicsUnit]::Pixel)
            } finally {
                $graphics.Restore($graphicsState)
                $windowPath.Dispose()
            }
            $bitmap.Save($OutputPath, [System.Drawing.Imaging.ImageFormat]::Png)
        } finally {
            $graphics.Dispose(); $bitmap.Dispose()
        }
    } finally {
        $source.Dispose(); $logo.Dispose()
    }
}

Save-StoreScreenshot $DarkScreenshot (Join-Path $outputDirectory 'Screenshot-01-Dark.png') $true `
    'Launch Android emulators with confidence' `
    'Find installed virtual devices automatically and start the right one in seconds.' `
    @('Quick Boot or Cold Boot', 'Clear progress and activity logs', 'Smart window positioning') $DarkCrop

Save-StoreScreenshot $LightScreenshot (Join-Path $outputDirectory 'Screenshot-02-Light.png') $false `
    'A native Windows experience' `
    'A responsive interface designed for Windows 10 and Windows 11.' `
    @('Light, dark, or system theme', 'Responsive Fluent layout', 'Small, focused, and fast') $LightCrop

Write-Host "Prepared 1920x1080 Store screenshots in $outputDirectory"
