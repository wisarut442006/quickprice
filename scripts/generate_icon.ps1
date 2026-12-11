<#
.SYNOPSIS
  Draws the app icon (kitchen scale + baht coin) as PNGs with System.Drawing.

.DESCRIPTION
  Outputs to assets/icon/:
    icon.png              1024x1024 full-bleed icon (legacy launcher icon)
    icon_foreground.png   1024x1024 transparent adaptive-icon foreground (art in safe zone)
    icon_monochrome.png   1024x1024 single-colour silhouette (Android 13+ themed icons)
    play_store_512.png    512x512 icon for the Play Console store listing

  Then run:  dart run flutter_launcher_icons

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts/generate_icon.ps1
#>
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$root = Join-Path $PSScriptRoot '..'
$outDir = Join-Path $root 'assets/icon'
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

# Palette (matches lib/core/theme/app_colors.dart)
function New-Color([string]$hex, [int]$alpha = 255) {
    $c = [System.Drawing.ColorTranslator]::FromHtml($hex)
    [System.Drawing.Color]::FromArgb($alpha, $c.R, $c.G, $c.B)
}
$Emerald     = New-Color '#10B981'
$EmeraldDeep = New-Color '#059669'
$EmeraldDark = New-Color '#047857'
$DialFill    = New-Color '#ECFDF5'
$Amber       = New-Color '#F59E0B'
$Slate       = New-Color '#0F172A'
$White       = New-Color '#FFFFFF'
$Clear       = [System.Drawing.Color]::FromArgb(0, 0, 0, 0)

function New-RoundedRect([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $p.AddArc($x, $y, $d, $d, 180, 90)
    $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $p.CloseFigure()
    return $p
}

function New-Circle([float]$cx, [float]$cy, [float]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $p.AddEllipse($cx - $r, $cy - $r, 2 * $r, 2 * $r)
    return $p
}

# Fills a path; with $cut = $true it punches a transparent hole instead.
function Set-Fill($g, $path, [System.Drawing.Color]$color, [bool]$cut = $false) {
    if ($cut) {
        $g.CompositingMode = [System.Drawing.Drawing2D.CompositingMode]::SourceCopy
        $color = $Clear
    }
    $brush = New-Object System.Drawing.SolidBrush($color)
    $g.FillPath($brush, $path)
    $brush.Dispose()
    $g.CompositingMode = [System.Drawing.Drawing2D.CompositingMode]::SourceOver
}

function Get-BahtFont {
    foreach ($name in @('Leelawadee UI', 'Leelawadee', 'Tahoma', 'Segoe UI')) {
        try { return New-Object System.Drawing.FontFamily($name) } catch { }
    }
    throw 'No font with the baht sign found.'
}
$BahtFamily = Get-BahtFont

# Draws the scale + coin inside a square art box at ($ox,$oy) with side $s.
# All coordinates below are fractions (0..1) of that box.
function Add-Art($g, [float]$ox, [float]$oy, [float]$s, [bool]$mono) {
    $X = { param($u) $ox + $u * $s }
    $Y = { param($v) $oy + $v * $s }
    $L = { param($u) $u * $s }

    # Soft drop shadow (colour icon only)
    if (-not $mono) {
        $shadow = New-RoundedRect (& $X 0.14) (& $Y 0.27) (& $L 0.72) (& $L 0.70) (& $L 0.14)
        Set-Fill $g $shadow (New-Color '#047857' 110)
    }

    # Weighing tray + stem
    $tray = New-RoundedRect (& $X 0.08) (& $Y 0.04) (& $L 0.84) (& $L 0.11) (& $L 0.055)
    Set-Fill $g $tray $White
    $stem = New-RoundedRect (& $X 0.43) (& $Y 0.12) (& $L 0.14) (& $L 0.16) (& $L 0.03)
    Set-Fill $g $stem $White

    # Scale body
    $body = New-RoundedRect (& $X 0.14) (& $Y 0.24) (& $L 0.72) (& $L 0.70) (& $L 0.14)
    Set-Fill $g $body $White

    # Dial: emerald ring + light face (mono: cut out)
    $cx = & $X 0.5; $cy = & $Y 0.565
    if ($mono) {
        Set-Fill $g (New-Circle $cx $cy (& $L 0.255)) $Clear $true
    } else {
        Set-Fill $g (New-Circle $cx $cy (& $L 0.255)) $Emerald
        Set-Fill $g (New-Circle $cx $cy (& $L 0.225)) $DialFill
    }

    # Tick marks on the upper arc
    $ink = if ($mono) { $White } else { $Slate }
    $pen = New-Object System.Drawing.Pen($ink, (& $L 0.022))
    $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    for ($i = 0; $i -le 6; $i++) {
        $deg = 200 + $i * (140 / 6)           # 200..340 deg (upper arc)
        $rad = $deg * [Math]::PI / 180
        $r1 = & $L 0.150; $r2 = & $L 0.190
        $g.DrawLine($pen,
            [float]($cx + $r1 * [Math]::Cos($rad)), [float]($cy + $r1 * [Math]::Sin($rad)),
            [float]($cx + $r2 * [Math]::Cos($rad)), [float]($cy + $r2 * [Math]::Sin($rad)))
    }
    $pen.Dispose()

    # Needle pointing up-right
    $needlePen = New-Object System.Drawing.Pen($ink, (& $L 0.04))
    $needlePen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $needlePen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $nrad = 305 * [Math]::PI / 180
    $nl = & $L 0.135   # stops short of the tick marks
    $g.DrawLine($needlePen, $cx, $cy, [float]($cx + $nl * [Math]::Cos($nrad)), [float]($cy + $nl * [Math]::Sin($nrad)))
    $needlePen.Dispose()

    # Hub
    $hubColor = if ($mono) { $White } else { $Amber }
    Set-Fill $g (New-Circle $cx $cy (& $L 0.048)) $hubColor

    # Baht coin, bottom-right, with an emerald separation ring
    $kx = & $X 0.76; $ky = & $Y 0.80
    Set-Fill $g (New-Circle $kx $ky (& $L 0.185)) $EmeraldDark $mono
    $coinColor = if ($mono) { $White } else { $Amber }
    Set-Fill $g (New-Circle $kx $ky (& $L 0.150)) $coinColor

    $glyph = New-Object System.Drawing.Drawing2D.GraphicsPath
    $fmt = New-Object System.Drawing.StringFormat
    $fmt.Alignment = [System.Drawing.StringAlignment]::Center
    $fmt.LineAlignment = [System.Drawing.StringAlignment]::Center
    $em = & $L 0.22
    $rect = New-Object System.Drawing.RectangleF(($kx - $em), ($ky - $em + (& $L 0.008)), (2 * $em), (2 * $em))
    $glyph.AddString([string][char]0x0E3F, $BahtFamily, [int][System.Drawing.FontStyle]::Bold, $em, $rect, $fmt)
    Set-Fill $g $glyph $Slate $mono
}

function Export-Icon([string]$file, [int]$size, [bool]$background, [float]$artFraction, [bool]$mono) {
    $bmp = New-Object System.Drawing.Bitmap($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.Clear($Clear)

    if ($background) {
        $rect = New-Object System.Drawing.Rectangle(0, 0, $size, $size)
        $grad = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect, $Emerald, $EmeraldDeep, [float]90)
        $g.FillRectangle($grad, $rect)
        $grad.Dispose()
    }

    $s = $size * $artFraction
    $o = ($size - $s) / 2
    Add-Art $g $o ($o + $size * 0.01) $s $mono

    $g.Dispose()
    $path = Join-Path $outDir $file
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Host "  $path"
}

Write-Host 'Generating icons:'
# Full icon: art fills ~70% of the square.
Export-Icon 'icon.png'            1024 $true  0.70 $false
Export-Icon 'play_store_512.png'   512 $true  0.70 $false
# Adaptive foreground: art must sit inside the 66/108 safe zone (masks crop the rest).
Export-Icon 'icon_foreground.png' 1024 $false 0.46 $false
Export-Icon 'icon_monochrome.png' 1024 $false 0.46 $true
Write-Host 'Done. Next: dart run flutter_launcher_icons'
