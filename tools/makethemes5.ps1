param(
    [string]$OutDir,
    [int]$Frames = 240,
    [string]$Only = '',
    [string]$Lib4 = (Join-Path $PSScriptRoot 'makethemes4.ps1'),
    [string]$Lib3 = (Join-Path $PSScriptRoot 'makethemes3.ps1'),
    [string]$Lib2 = (Join-Path $PSScriptRoot 'makethemes2.ps1')
)
# More big-text themes. Loads helpers from the earlier scripts without rebuilding their themes.
$myOnly5 = $Only
. $Lib4 -OutDir $OutDir -Frames $Frames -Only '__none__' -Lib3 $Lib3 -Lib2 $Lib2
$Only = $myOnly5

$glassTop = [Drawing.Color]::FromArgb(125, 6, 8, 20); $glassBot = [Drawing.Color]::FromArgb(165, 3, 4, 12)
$edge = [Drawing.Color]::FromArgb(90, 255, 255, 255)

# =====================================================================
# 13. RACE DASH (instrument cluster)
# =====================================================================
$rdBase = New-Layer
for ($yy = 0; $yy -lt $H; $yy += 4) {
    for ($xx = 0; $xx -lt $W; $xx += 4) {
        $hex = if ((($xx + $yy) / 4) % 2 -eq 0) { '#0E1015' } else { '#14171E' }
        Put-Fill $rdBase.g $hex 255 $xx $yy 4 4
    }
}
$rdBase.g.Dispose()
$rndR = New-Object Random(88)
$rdStreaks = 1..30 | ForEach-Object { @{ x0 = $rndR.NextDouble(); y = $rndR.Next(0, $H); len = $rndR.Next(24, 80); k = $rndR.Next(1, 4); red = ($rndR.Next(3) -ne 0); al = $rndR.Next(50, 130) } }
$rdBg = {
    param($g, $t)
    $g.DrawImageUnscaled($rdBase.bmp, 0, 0)
    Put-Blob $g 160 252 240 (70 + 12 * [Math]::Sin($TAU * 2 * $t)) ([Drawing.Color]::FromArgb([int](120 + 50 * [Math]::Sin($TAU * 2 * $t)), 255, 40, 40))
    foreach ($s in $rdStreaks) {
        $x = (Get-Frac ($s.x0 + $s.k * $t)) * ($W + 2 * $s.len) - $s.len
        $c1 = if ($s.red) { [Drawing.Color]::FromArgb($s.al, 255, 60, 60) } else { [Drawing.Color]::FromArgb($s.al, 255, 255, 255) }
        $br = New-Object Drawing.Drawing2D.LinearGradientBrush((New-P ($x - $s.len - 1) 0), (New-P ($x + 1) 0), [Drawing.Color]::FromArgb(0, $c1.R, $c1.G, $c1.B), $c1)
        $g.FillRectangle($br, [single]($x - $s.len), [single]$s.y, [single]$s.len, 2); $br.Dispose()
    }
}
$rdDials = @(@{ cx = 82; t = 'CPU'; m = 0 }, @{ cx = 238; t = 'GPU'; m = 1 })
$rdUi = {
    param($g)
    $cy = 126; $r = 70
    Put-Panel $g 104 5 112 38 6 ([Drawing.Color]::FromArgb(235, 6, 22, 14)) ([Drawing.Color]::FromArgb(235, 4, 14, 9)) (Get-C 150 '#2EE59D') $null
    foreach ($d in $rdDials) {
        $cx = $d.cx
        Put-Dot $g ([Drawing.Color]::FromArgb(238, 18, 20, 28)) ($cx - $r) ($cy - $r) (2 * $r) (2 * $r)
        $rim = New-Object Drawing.Pen((Get-C 255 '#444B5C'), 2); $g.DrawEllipse($rim, ($cx - $r), ($cy - $r), (2 * $r), (2 * $r)); $rim.Dispose()
        $ar = 62
        foreach ($sg in @(@('#2EE59D', 150, 120), @('#FFD23F', 270, 72), @('#FF3B3B', 342, 48))) {
            $pen = New-Object Drawing.Pen((Get-C 255 $sg[0]), 7)
            $g.DrawArc($pen, ($cx - $ar), ($cy - $ar), (2 * $ar), (2 * $ar), $sg[1], $sg[2]); $pen.Dispose()
        }
        for ($a = 150; $a -le 390; $a += 20) {
            $rad = $a * [Math]::PI / 180; $major = (($a - 150) % 40 -eq 0)
            $r1 = if ($major) { 47 } else { 51 }
            $tp = New-Object Drawing.Pen([Drawing.Color]::FromArgb(210, 255, 255, 255), $(if ($major) { 2 } else { 1 }))
            $g.DrawLine($tp, [single]($cx + $r1 * [Math]::Cos($rad)), [single]($cy + $r1 * [Math]::Sin($rad)), [single]($cx + 56 * [Math]::Cos($rad)), [single]($cy + 56 * [Math]::Sin($rad))); $tp.Dispose()
        }
        Put-Dot $g ([Drawing.Color]::FromArgb(255, 18, 20, 28)) ($cx - 45) ($cy - 45) 90 90
        Put-Text $g $d.t 'Segoe UI' 10 (Get-C 255 '#9AA4B8') $cx ($cy - 33)
    }
    Put-Panel $g 6 203 308 32 6 ([Drawing.Color]::FromArgb(215, 14, 16, 22)) ([Drawing.Color]::FromArgb(235, 8, 9, 13)) (Get-C 255 '#444B5C') $null
    $i = 0
    foreach ($lb in @(@('PWR', '#2EE59D'), @('RAM', '#FFD23F'), @('PWR', '#FF6B6B'))) { Put-Text $g $lb[0] 'Segoe UI' 9.5 (Get-C 255 $lb[1]) (10 + 100 * $i) 219.5 'L'; $i++ }
}
$rdEl = {
    Add-Clock 160 24 23 '#7CFFB2' 52 25 11 '#9AA4B8' 268 24 14 '#FFFFFF'
    foreach ($d in $rdDials) {
        Add-S $d.cx 124 $d.m 1 30 '#FFFFFF'
        Add-S $d.cx 163 $d.m 2 18 '#FFD23F'
    }
    Add-S 74 219 0 4 14 '#FFFFFF'; Add-S 178 219 2 2 14 '#FFFFFF'; Add-S 284 219 1 4 14 '#FFFFFF'
}
Build-Theme 'RaceDash' $YH 134 $rdUi $rdEl $rdBg 0.2

# =====================================================================
# 14. CYBER CITY (neon skyline in the rain)
# =====================================================================
$rndC = New-Object Random(404)
$ccLayer = New-Layer
$cg = $ccLayer.g; $cg.SmoothingMode = 'None'; $cg.PixelOffsetMode = 'None'
Put-VGrad $cg 0 $H @('#07031A', '#22093F', '#5A1466', '#0A0618') ([single[]]@(0, 0.45, 0.82, 1))
$cg.SmoothingMode = 'AntiAlias'
Put-Blob $cg 160 196 240 60 (Get-C 150 '#FF3CAC')
$cg.SmoothingMode = 'None'
$ccBlink = New-Object Collections.ArrayList
$neon = '#FFD86B', '#6BE4FF', '#FF6BD6', '#FFFFFF'
$bx = 0
while ($bx -lt $W) {
    $bw = $rndC.Next(18, 34); $bh = $rndC.Next(60, 130)
    Put-Fill $cg '#1B1038' 255 $bx (214 - $bh) $bw $bh
    for ($wy = 214 - $bh + 5; $wy -lt 208; $wy += 7) { for ($wx = $bx + 3; $wx -lt $bx + $bw - 3; $wx += 5) { if ($rndC.Next(4) -eq 0) { Put-Fill $cg '#6A4E9C' 255 $wx $wy 2 3 } } }
    $bx += $bw + $rndC.Next(0, 5)
}
$bx = -6
while ($bx -lt $W) {
    $bw = $rndC.Next(26, 48); $bh = $rndC.Next(36, 96)
    Put-Fill $cg '#0A0618' 255 $bx (216 - $bh) $bw $bh
    if ($rndC.Next(3) -eq 0) { Put-Fill $cg '#0A0618' 255 ($bx + $bw / 2 - 1) (216 - $bh - 12) 2 12 }
    for ($wy = 216 - $bh + 6; $wy -lt 208; $wy += 9) {
        for ($wx = $bx + 4; $wx -lt $bx + $bw - 5; $wx += 7) {
            $roll = $rndC.Next(10)
            if ($roll -lt 4) { Put-Fill $cg $neon[$rndC.Next(0, 3)] 255 $wx $wy 4 5 }
            elseif ($roll -eq 4) { [void]$ccBlink.Add(@{ x = $wx; y = $wy; hex = $neon[$rndC.Next(0, 4)]; k = $rndC.Next(1, 6); p = $rndC.NextDouble() }) }
        }
    }
    $bx += $bw + $rndC.Next(2, 8)
}
Put-Fill $cg '#06030F' 255 0 216 $W 24
$cg.SmoothingMode = 'AntiAlias'
for ($i = 0; $i -lt 14; $i++) { Put-Blob $cg ($rndC.Next(0, $W)) 230 ($rndC.Next(5, 12)) 16 (Get-C 120 $neon[$rndC.Next(0, 3)]) }
$cg.Dispose()
$ccRain = 1..110 | ForEach-Object { @{ x = $rndC.Next(0, $W + 60); p = $rndC.NextDouble(); k = $rndC.Next(2, 5); len = $rndC.Next(8, 15); al = $rndC.Next(70, 150) } }
$ccBg = {
    param($g, $t)
    $g.DrawImageUnscaled($ccLayer.bmp, 0, 0)
    foreach ($b in $ccBlink) { if ([Math]::Sin($TAU * ($b.k * $t + $b.p)) -gt 0) { Put-Fill $g $b.hex 255 $b.x $b.y 4 5 } }
    if ($t -gt 0.40 -and $t -lt 0.44) { Put-Fill $g '#DCE6FF' ([int](90 * [Math]::Sin([Math]::PI * ($t - 0.40) / 0.04))) 0 0 $W $H }
    foreach ($r in $ccRain) {
        $y = (Get-Frac ($r.k * $t + $r.p)) * ($H + 30) - 15
        $x = $r.x - 0.25 * $y
        $pen = New-Object Drawing.Pen([Drawing.Color]::FromArgb($r.al, 170, 215, 255), 1)
        $g.DrawLine($pen, [single]$x, [single]$y, [single]($x - 0.25 * $r.len), [single]($y + $r.len)); $pen.Dispose()
    }
}
$ccTiles = @(
    @{ x = 6;   y = 40;  t = 'CPU TEMP'; a = '#6BE4FF'; e = @(0, 1); pt = 34 },
    @{ x = 163; y = 40;  t = 'GPU TEMP'; a = '#FF6BD6'; e = @(1, 1); pt = 34 },
    @{ x = 6;   y = 122; t = 'CPU LOAD'; a = '#6BE4FF'; e = @(0, 2); pt = 32 },
    @{ x = 163; y = 122; t = 'GPU LOAD'; a = '#FF6BD6'; e = @(1, 2); pt = 32 }
)
$ccUi = {
    param($g)
    foreach ($tile in $ccTiles) {
        $path = New-RR $tile.x $tile.y 151 78 8
        $fill = New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(165, 8, 3, 22)); $g.FillPath($fill, $path); $fill.Dispose()
        $glow = New-Object Drawing.Pen((Get-C 70 $tile.a), 5); $g.DrawPath($glow, $path); $glow.Dispose()
        $pen = New-Object Drawing.Pen((Get-C 255 $tile.a), 1.6); $g.DrawPath($pen, $path); $pen.Dispose(); $path.Dispose()
        Put-Text $g $tile.t 'Segoe UI' 8 (Get-C 255 $tile.a) ($tile.x + 10) ($tile.y + 12) 'L'
    }
    Put-Panel $g 6 204 308 32 8 ([Drawing.Color]::FromArgb(170, 8, 3, 22)) ([Drawing.Color]::FromArgb(200, 4, 2, 12)) $edge $null
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#6BE4FF') 15 220.5 'L'
    Put-Text $g 'FAN' 'Segoe UI' 10 (Get-C 255 '#FF6BD6') 150 220.5 'L'
}
$ccEl = {
    Add-Clock 60 20 24 '#FFFFFF' 172 21 11 '#FF8AD8' 272 20 15 '#6BE4FF'
    foreach ($tile in $ccTiles) { Add-S ($tile.x + 75) ($tile.y + 47) $tile.e[0] $tile.e[1] $tile.pt '#FFFFFF' }
    Add-S 82 220 2 2 16 '#FFFFFF'
    Add-S 244 220 5 1 15 '#FFFFFF'
}
Build-Theme 'CyberCity' $YH 134 $ccUi $ccEl $ccBg 0.1

# =====================================================================
# 15. CAMPFIRE (night camp under the stars)
# =====================================================================
$rndG = New-Object Random(808)
$cfLayer = New-Layer
$fg = $cfLayer.g
Put-VGrad $fg 0 $H @('#040716', '#0B1736', '#1B2D52', '#1B2D52') ([single[]]@(0, 0.5, 0.85, 1))
Put-Blob $fg 160 98 34 34 (Get-C 120 '#BFD8FF')
Put-Dot $fg (Get-C 255 '#EEF4FF') 151 89 18 18
Put-Dot $fg (Get-C 255 '#0E1C3E') 156 86 16 16
Put-Ridge $fg (Get-C 255 '#0A1428') 188 8 46 4 17 0.9
foreach ($tx in 6, 24, 268, 288, 308) { Put-Pine $fg $tx 210 ($rndG.Next(34, 50)) (Get-C 255 '#04080F') }
Put-Ridge $fg (Get-C 255 '#060A10') 207 2 34 1 11 0.5
Put-Poly $fg (Get-C 255 '#C25A2C') @(34, 208, 68, 168, 84, 208)
Put-Poly $fg (Get-C 255 '#7A3318') @(68, 168, 104, 208, 84, 208)
Put-Poly $fg (Get-C 255 '#1A0C08') @(52, 208, 68, 184, 78, 208)
$lp = New-Object Drawing.Pen((Get-C 255 '#4A2A16'), 5); $lp.StartCap = 'Round'; $lp.EndCap = 'Round'
$fg.DrawLine($lp, 144, 214, 176, 208); $fg.DrawLine($lp, 144, 208, 176, 214); $lp.Dispose()
$fg.Dispose()
$cfStars = 1..60 | ForEach-Object { @{ x = $rndG.Next(0, $W); y = $rndG.Next(0, 180); s = 0.9 + $rndG.NextDouble() * 1.3; k = $rndG.Next(1, 5); p = $rndG.NextDouble() } }
$cfSparks = 1..20 | ForEach-Object { @{ dx = $rndG.Next(-14, 15); p = $rndG.NextDouble(); k = $rndG.Next(1, 4); sw = 3 + $rndG.NextDouble() * 8; k2 = $rndG.Next(1, 4); p2 = $rndG.NextDouble() } }
function Put-Flame($g, [string]$hex, [double]$cx, [double]$by, [double]$bw, [double]$fh, [double]$sway) {
    $pts = [Drawing.PointF[]]@((New-P ($cx - $bw) $by), (New-P ($cx - $bw * 0.75) ($by - $fh * 0.4)), (New-P ($cx + $sway) ($by - $fh)), (New-P ($cx + $bw * 0.75) ($by - $fh * 0.4)), (New-P ($cx + $bw) $by))
    $b = New-Object Drawing.SolidBrush((Get-C 255 $hex))
    $g.FillClosedCurve($b, $pts, [Drawing.Drawing2D.FillMode]::Winding, 0.5); $b.Dispose()
}
$cfBg = {
    param($g, $t)
    $g.DrawImageUnscaled($cfLayer.bmp, 0, 0)
    foreach ($s in $cfStars) {
        $al = [int](60 + 190 * (0.5 + 0.5 * [Math]::Sin($TAU * ($s.k * $t + $s.p))))
        Put-Dot $g ([Drawing.Color]::FromArgb($al, 255, 255, 255)) $s.x $s.y $s.s $s.s
    }
    $fl = 0.5 + 0.3 * [Math]::Sin($TAU * 7 * $t) + 0.2 * [Math]::Sin($TAU * 13 * $t)
    Put-Blob $g 160 206 (110 + 12 * $fl) (70 + 8 * $fl) ([Drawing.Color]::FromArgb([int](135 + 45 * $fl), 255, 120, 30))
    Put-Blob $g 160 218 150 14 ([Drawing.Color]::FromArgb(150, 255, 150, 50))
    Put-Flame $g '#FF4A1C' 160 212 15 (44 + 9 * [Math]::Sin($TAU * 7 * $t) + 5 * [Math]::Sin($TAU * 11 * $t)) (5 * [Math]::Sin($TAU * 5 * $t))
    Put-Flame $g '#FFA22B' 158 212 10 (32 + 7 * [Math]::Sin($TAU * 9 * $t + 1) + 4 * [Math]::Sin($TAU * 14 * $t)) (4 * [Math]::Sin($TAU * 6 * $t + 2))
    Put-Flame $g '#FFE9A0' 161 212 5.5 (19 + 5 * [Math]::Sin($TAU * 12 * $t + 2)) (2.5 * [Math]::Sin($TAU * 8 * $t + 1))
    foreach ($s in $cfSparks) {
        $pr = Get-Frac ($s.k * $t + $s.p)
        $y = 196 - $pr * 96
        $x = 160 + $s.dx * (0.3 + $pr) + $s.sw * [Math]::Sin($TAU * ($s.k2 * $t + $s.p2))
        Put-Dot $g ([Drawing.Color]::FromArgb([int](255 * (1 - $pr)), 255, 190, 90)) $x $y 2 2
    }
}
$cfUi = {
    param($g)
    Put-Chip $g 'CPU' '#FFC27A' 60 66 44 18 9.5 '#1A0C06'
    Put-Chip $g 'GPU' '#9FD8FF' 216 66 44 18 9.5 '#06101E'
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#FFC27A') 10 227 'L'
    Put-Text $g 'FAN' 'Segoe UI' 10 (Get-C 255 '#FFC27A') 186 227 'L'
}
$cfEl = {
    Add-Clock 98 31 36 '#FFFFFF' 250 19 12 '#FFC27A' 250 43 15 '#FFFFFF'
    Add-S 82 114 0 1 34 '#FFFFFF';  Add-S 82 152 0 2 19 '#FFC27A'
    Add-S 238 114 1 1 34 '#FFFFFF'; Add-S 238 152 1 2 19 '#9FD8FF'
    Add-S 72 227 2 2 15 '#FFFFFF'
    Add-S 268 227 5 1 13 '#FFFFFF'
}
Build-Theme 'Campfire' $YH 134 $cfUi $cfEl $cfBg 0.05

# =====================================================================
# 16. NEON EQUALIZER (split screen with dancing bars)
# =====================================================================
$rndQ = New-Object Random(321)
$eqBars = 0..31 | ForEach-Object { @{ k1 = $rndQ.Next(1, 4); p1 = $rndQ.NextDouble(); k2 = $rndQ.Next(4, 9); p2 = $rndQ.NextDouble(); k3 = $rndQ.Next(9, 15); p3 = $rndQ.NextDouble() } }
$eqBg = {
    param($g, $t)
    $lb = New-Object Drawing.Drawing2D.LinearGradientBrush((New-P 0 -1), (New-P 0 ($H + 1)), (Get-C 255 '#031019'), (Get-C 255 '#07303F'))
    $g.FillRectangle($lb, 0, 0, 160, $H); $lb.Dispose()
    $rb = New-Object Drawing.Drawing2D.LinearGradientBrush((New-P 0 -1), (New-P 0 ($H + 1)), (Get-C 255 '#160314'), (Get-C 255 '#3D0A36'))
    $g.FillRectangle($rb, 160, 0, 160, $H); $rb.Dispose()
    Put-Blob $g 80 (120 + 30 * [Math]::Sin($TAU * $t)) 120 90 (Get-C 60 '#19E3FF')
    Put-Blob $g 240 (120 - 30 * [Math]::Sin($TAU * $t)) 120 90 (Get-C 60 '#FF3CAC')
    $g.SmoothingMode = 'None'; $g.PixelOffsetMode = 'None'
    for ($i = 0; $i -lt 32; $i++) {
        $b = $eqBars[$i]
        $mix = 0.5 + 0.25 * [Math]::Sin($TAU * ($b.k1 * $t + $b.p1)) + 0.17 * [Math]::Sin($TAU * ($b.k2 * $t + $b.p2)) + 0.08 * [Math]::Sin($TAU * ($b.k3 * $t + $b.p3))
        $bh = [int](14 + 104 * $mix)
        $hex = if ($i -lt 16) { '#19E3FF' } else { '#FF3CAC' }
        for ($seg = 0; $seg -lt $bh; $seg += 6) { Put-Fill $g $hex ([int](95 - 50 * $seg / 118)) ($i * 10 + 1) (236 - $seg - 4) 8 4 }
        Put-Fill $g '#FFFFFF' 130 ($i * 10 + 1) (236 - $bh - 6) 8 2
    }
    $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'
}
$eqUi = {
    param($g)
    Put-Panel $g 100 5 120 38 19 ([Drawing.Color]::FromArgb(200, 6, 6, 16)) ([Drawing.Color]::FromArgb(225, 3, 3, 10)) ([Drawing.Color]::FromArgb(140, 255, 255, 255)) $null
    $dv = New-Object Drawing.Pen([Drawing.Color]::FromArgb(70, 255, 255, 255), 1); $g.DrawLine($dv, 160, 52, 160, 192); $dv.Dispose()
    Put-Text $g 'CPU' 'Segoe UI' 15 (Get-C 255 '#19E3FF') 80 70
    Put-Text $g 'GPU' 'Segoe UI' 15 (Get-C 255 '#FF3CAC') 240 70
    Put-Panel $g 6 202 308 33 9 ([Drawing.Color]::FromArgb(185, 6, 6, 16)) ([Drawing.Color]::FromArgb(210, 3, 3, 10)) $edge $null
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#19E3FF') 15 219 'L'
    Put-Text $g 'FAN' 'Segoe UI' 10 (Get-C 255 '#FF3CAC') 150 219 'L'
}
$eqEl = {
    Add-Clock 160 24 22 '#FFFFFF' 50 25 12 '#7FF0FF' 272 24 15 '#FF9AD5'
    Add-S 80 113 0 1 38 '#FFFFFF';  Add-S 80 162 0 2 24 '#FFFFFF'
    Add-S 240 113 1 1 38 '#FFFFFF'; Add-S 240 162 1 2 24 '#FFFFFF'
    Add-S 82 219 2 2 16 '#FFFFFF'
    Add-S 244 219 5 1 15 '#FFFFFF'
}
Build-Theme 'NeonEqualizer' $YH 134 $eqUi $eqEl $eqBg 0.27
