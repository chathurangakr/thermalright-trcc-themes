param(
    [string]$OutDir,
    [int]$Frames = 240,
    [string]$Only = '',
    [string]$Lib5 = (Join-Path $PSScriptRoot 'makethemes5.ps1'),
    [string]$Lib4 = (Join-Path $PSScriptRoot 'makethemes4.ps1'),
    [string]$Lib3 = (Join-Path $PSScriptRoot 'makethemes3.ps1'),
    [string]$Lib2 = (Join-Path $PSScriptRoot 'makethemes2.ps1')
)
# Vice-style sunset theme (original artwork). Loads helpers from the earlier scripts.
$myOnly6 = $Only
. $Lib5 -OutDir $OutDir -Frames $Frames -Only '__none__' -Lib4 $Lib4 -Lib3 $Lib3 -Lib2 $Lib2
$Only = $myOnly6

# =====================================================================
# 17. VICE SUNSET
# =====================================================================
$rndV = New-Object Random(2026)
$HZ = 120   # horizon
$vsLayer = New-Layer
$vg = $vsLayer.g
Put-VGrad $vg 0 $HZ @('#24104F', '#6A2A9E', '#E0458F', '#FF8A5C', '#FFD27A') ([single[]]@(0, 0.32, 0.62, 0.86, 1))
Put-Blob $vg 160 112 120 80 (Get-C 200 '#FFE3A0')
$sunB = New-Object Drawing.Drawing2D.LinearGradientBrush((New-P 0 63), (New-P 0 159), (Get-C 255 '#FFF2B0'), (Get-C 255 '#FF5E7E'))
$vg.FillEllipse($sunB, 114, 64, 92, 92); $sunB.Dispose()
# ocean
Put-VGrad $vg $HZ 212 @('#FF8A8A', '#B0408F', '#4A1F80', '#1C0C40') ([single[]]@(0, 0.2, 0.55, 1))
# distant skyline
$vg.SmoothingMode = 'None'; $vg.PixelOffsetMode = 'None'
foreach ($cl in @(@(56, 112), @(204, 270))) {
    $bx = $cl[0]
    while ($bx -lt $cl[1]) {
        $bw = $rndV.Next(5, 11); $bh = $rndV.Next(6, 30)
        Put-Fill $vg '#4A1A78' 255 $bx ($HZ - $bh) $bw $bh
        for ($wy = $HZ - $bh + 2; $wy -lt $HZ - 2; $wy += 4) { if ($rndV.Next(2) -eq 0) { Put-Fill $vg '#FFD27A' 255 ($bx + $rndV.Next(1, $bw - 1)) $wy 1 2 } }
        $bx += $bw + $rndV.Next(0, 3)
    }
}
Put-Fill $vg '#3A1466' 255 0 ($HZ - 2) $W 2
$vg.SmoothingMode = 'AntiAlias'; $vg.PixelOffsetMode = 'HighQuality'
# beach
Put-Ridge $vg (Get-C 255 '#120726') 212 2 40 1 13 0.7
$vg.Dispose()

$vsClouds = 1..6 | ForEach-Object { @{ x0 = $rndV.NextDouble(); y = $rndV.Next(54, 104); rx = $rndV.Next(44, 90); ry = $rndV.Next(3, 7); pink = ($_ % 2 -eq 0) } }
$vsShim = 1..26 | ForEach-Object { @{ y = $rndV.Next($HZ + 3, 210); off = $rndV.NextDouble() - 0.5; len = $rndV.Next(6, 20); k = $rndV.Next(1, 5); p = $rndV.NextDouble() } }
$vsBirds = @(@{ x0 = 0.15; y = 70; p = 0.0 }, @{ x0 = 0.22; y = 78; p = 0.3 }, @{ x0 = 0.60; y = 62; p = 0.6 })
$vsPalms = @(
    @{ bx = 14;  by = 244; tx = 40;  ty = 74; p = 0.0; s = 1.0 },
    @{ bx = 306; by = 244; tx = 282; ty = 84; p = 0.4; s = 0.9 },
    @{ bx = 64;  by = 244; tx = 76;  ty = 104; p = 0.7; s = 0.62 }
)
$vsFronds = -172, -148, -118, -90, -62, -32, -8, 16, 196
function Put-Palm($g, $pm, [double]$t) {
    $col = Get-C 255 '#0E0520'
    $sway = 5 * [Math]::Sin($TAU * (2 * $t + $pm.p))
    $tx = $pm.tx + $sway * 0.5; $ty = $pm.ty
    $pen = New-Object Drawing.Pen($col, [single](6 * $pm.s)); $pen.StartCap = 'Round'; $pen.EndCap = 'Round'
    $g.DrawBezier($pen, [single]$pm.bx, [single]$pm.by, [single]($pm.bx - 6), [single](($pm.by + $ty) / 2 + 30), [single]($tx - 10), [single]($ty + 50), [single]$tx, [single]$ty)
    foreach ($a in $vsFronds) {
        $rad = ($a + $sway) * [Math]::PI / 180
        $len = 44 * $pm.s
        $ex = $tx + $len * [Math]::Cos($rad); $ey = $ty + $len * [Math]::Sin($rad) * 0.7 + 16 * $pm.s
        $mx = $tx + $len * 0.55 * [Math]::Cos($rad); $my = $ty + $len * 0.55 * [Math]::Sin($rad) * 0.7 - 10 * $pm.s
        $pen.Width = [single](4.5 * $pm.s)
        $g.DrawBezier($pen, [single]$tx, [single]$ty, [single]$mx, [single]$my, [single]$mx, [single]$my, [single]$ex, [single]$ey)
        $pen.Width = [single](2.2 * $pm.s)
        $g.DrawLine($pen, [single]$mx, [single]($my + 4 * $pm.s), [single](($mx + $ex) / 2), [single](($my + $ey) / 2 + 9 * $pm.s))
    }
    $pen.Dispose()
    Put-Dot $g $col ($tx - 4 * $pm.s) ($ty - 3 * $pm.s) (8 * $pm.s) (8 * $pm.s)
}
$vsBg = {
    param($g, $t)
    $g.DrawImageUnscaled($vsLayer.bmp, 0, 0)
    $g.SetClip((New-Object Drawing.Rectangle(0, 0, $W, ($HZ - 2))))
    foreach ($c in $vsClouds) {
        $x = (Get-Frac ($c.x0 + $t)) * ($W + 2 * $c.rx) - $c.rx
        $col = if ($c.pink) { Get-C 150 '#FF9AD0' } else { Get-C 150 '#5A2494' }
        Put-Blob $g $x $c.y $c.rx $c.ry $col
    }
    $g.ResetClip()
    foreach ($s in $vsShim) {
        $half = 8 + ($s.y - $HZ) * 0.55
        $x = 160 + $s.off * 2 * $half
        $al = [int](210 * [Math]::Pow(0.5 + 0.5 * [Math]::Sin($TAU * ($s.k * $t + $s.p)), 2))
        $pen = New-Object Drawing.Pen([Drawing.Color]::FromArgb($al, 255, 236, 180), 1.4)
        $g.DrawLine($pen, [single]($x - $s.len / 2), [single]$s.y, [single]($x + $s.len / 2), [single]$s.y); $pen.Dispose()
    }
    # speedboat with wake
    $bxp = (Get-Frac ($t + 0.2)) * ($W + 80) - 40
    $wk = New-Object Drawing.Drawing2D.LinearGradientBrush((New-P ($bxp - 47) 0), (New-P ($bxp + 1) 0), [Drawing.Color]::FromArgb(0, 255, 255, 255), [Drawing.Color]::FromArgb(220, 255, 255, 255))
    $g.FillRectangle($wk, [single]($bxp - 46), 126.5, 46, 1.5); $wk.Dispose()
    Put-Poly $g (Get-C 255 '#1C0C40') @(($bxp - 8), 123, ($bxp + 9), 123, ($bxp + 5), 127.5, ($bxp - 7), 127.5)
    Put-Poly $g (Get-C 255 '#1C0C40') @(($bxp - 3), 123, ($bxp - 1), 119.5, ($bxp + 3), 123)
    foreach ($b in $vsBirds) {
        $x = (Get-Frac ($b.x0 + $t)) * ($W + 40) - 20
        $flap = 3 * [Math]::Sin($TAU * (10 * $t + $b.p))
        $pen = New-Object Drawing.Pen((Get-C 255 '#1C0C40'), 1.4)
        $g.DrawLine($pen, [single]($x - 5), [single]($b.y - $flap), [single]$x, [single]$b.y)
        $g.DrawLine($pen, [single]$x, [single]$b.y, [single]($x + 5), [single]($b.y - $flap)); $pen.Dispose()
    }
    foreach ($pm in $vsPalms) { Put-Palm $g $pm $t }
}
$vsCards = @(@{ x = 6; t = 'CPU'; a = '#FF5FD2'; m = 0 }, @{ x = 163; t = 'GPU'; a = '#3DF5E6'; m = 1 })
$vsUi = {
    param($g)
    $ft = [Drawing.Color]::FromArgb(150, 22, 8, 48); $fb = [Drawing.Color]::FromArgb(190, 10, 4, 26)
    foreach ($c in $vsCards) {
        $path = New-RR $c.x 132 151 76 12
        $fill = New-Object Drawing.Drawing2D.LinearGradientBrush((New-P 0 131), (New-P 0 209), $ft, $fb)
        $g.FillPath($fill, $path); $fill.Dispose()
        $glow = New-Object Drawing.Pen((Get-C 70 $c.a), 5); $g.DrawPath($glow, $path); $glow.Dispose()
        $pen = New-Object Drawing.Pen((Get-C 255 $c.a), 1.6); $g.DrawPath($pen, $path); $pen.Dispose(); $path.Dispose()
        Put-Chip $g $c.t $c.a ($c.x + 9) 140 42 18 9.5 '#160630'
    }
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#FF5FD2') 12 226 'L'
    Put-Text $g 'FAN' 'Segoe UI' 10 (Get-C 255 '#3DF5E6') 176 226 'L'
}
$vsEl = {
    Add-Clock 150 29 33 '#FFFFFF' 262 17 11 '#FFC2EC' 262 40 15 '#FFFFFF'
    foreach ($c in $vsCards) {
        Add-S ($c.x + 110) 149 $c.m 2 17 $c.a
        Add-S ($c.x + 75) 183 $c.m 1 32 '#FFFFFF'
    }
    Add-S 76 226 2 2 15 '#FFFFFF'
    Add-S 258 226 5 1 14 '#FFFFFF'
}
Build-Theme 'ViceSunset' $YH 134 $vsUi $vsEl $vsBg 0.35
