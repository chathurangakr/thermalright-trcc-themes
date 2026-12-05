param(
    [string]$OutDir,
    [int]$Frames = 240,
    [string]$Only = '',
    [string]$LibDir = $PSScriptRoot
)
# Superhero-comic style themes (original artwork). Loads helpers from the earlier scripts.
$myOnly9 = $Only
. (Join-Path $LibDir 'makethemes8.ps1') -OutDir $OutDir -Frames $Frames -Only '__none__' -LibDir $LibDir
$Only = $myOnly9

function Put-Outline($g, $color, [single]$wd, [single[]]$xy) {
    $pts = New-Object 'Collections.Generic.List[Drawing.PointF]'
    for ($i = 0; $i -lt $xy.Length; $i += 2) { $pts.Add((New-P $xy[$i] $xy[$i + 1])) }
    $pen = New-Object Drawing.Pen($color, $wd); $pen.LineJoin = 'Miter'
    $g.DrawPolygon($pen, $pts.ToArray()); $pen.Dispose()
}
function Get-Burst([double]$cx, [double]$cy, [double]$ro, [double]$ri, [int]$n, [double]$rot) {
    $xy = New-Object 'Collections.Generic.List[single]'
    for ($i = 0; $i -lt 2 * $n; $i++) {
        $r = if ($i % 2) { $ri } else { $ro }
        $a = $rot + [Math]::PI * $i / $n
        $xy.Add([single]($cx + $r * [Math]::Cos($a))); $xy.Add([single]($cy + $r * [Math]::Sin($a)))
    }
    , $xy.ToArray()
}
function Put-TextR($g, [string]$s, [string]$font, [single]$pt, $color, [single]$x, [single]$y) {
    $f = New-Object Drawing.Font($font, $pt, [Drawing.FontStyle]::Regular, [Drawing.GraphicsUnit]::Point)
    $b = New-Object Drawing.SolidBrush($color); $g.DrawString($s, $f, $b, $x, $y, $sfC); $b.Dispose(); $f.Dispose()
}

# =====================================================================
# 26. ARMOR CORE (red and gold plating around a glowing core)
# =====================================================================
$acLayer = New-Layer
$ag = $acLayer.g
Put-VGrad $ag 0 $H @('#3E070D', '#1C0307', '#0B0103') ([single[]]@(0, 0.55, 1))
$hexPen = New-Object Drawing.Pen((Get-C 40 '#E8B84A'), 1)
$hr = 11; $hw = $hr * [Math]::Sqrt(3)
for ($row = -1; $row -lt 16; $row++) {
    for ($col = -1; $col -lt 19; $col++) {
        $hcx = $col * $hw + $(if ($row % 2) { $hw / 2 } else { 0 }); $hcy = $row * $hr * 1.5
        $pts = 0..5 | ForEach-Object { New-P ($hcx + $hr * [Math]::Cos([Math]::PI / 180 * (60 * $_ - 30))) ($hcy + $hr * [Math]::Sin([Math]::PI / 180 * (60 * $_ - 30))) }
        $ag.DrawPolygon($hexPen, [Drawing.PointF[]]$pts)
    }
}
$hexPen.Dispose(); $ag.Dispose()
$acBg = {
    param($g, $t)
    $g.DrawImageUnscaled($acLayer.bmp, 0, 0)
    $sx = (Get-Frac $t) * ($W + 200) - 100
    Put-Blob $g $sx 120 46 200 (Get-C 70 '#FFB84A')
    $pulse = 0.5 + 0.5 * [Math]::Sin($TAU * 3 * $t)
    $cx = 160; $cy = 124
    Put-Blob $g $cx $cy (74 + 8 * $pulse) (74 + 8 * $pulse) ([Drawing.Color]::FromArgb([int](150 + 70 * $pulse), 110, 230, 255))
    Put-Dot $g ([Drawing.Color]::FromArgb(255, 10, 20, 28)) ($cx - 43) ($cy - 43) 86 86
    Put-Arcs $g $cx $cy 47 (Get-C 220 '#E8B84A') 1.5 (-360 * $t) @(0, 360) $true
    $pen = New-Object Drawing.Pen((Get-C 255 '#D8F8FF'), 5); $g.DrawEllipse($pen, ($cx - 39), ($cy - 39), 78, 78); $pen.Dispose()
    $g.TranslateTransform($cx, $cy); $g.RotateTransform([single](360 * $t))
    for ($i = 0; $i -lt 10; $i++) { $g.RotateTransform(36); Put-Fill $g '#BFF4FF' 255 -4.5 -32 9 11 }
    $g.ResetTransform()
    Put-Blob $g $cx $cy 26 26 ([Drawing.Color]::FromArgb(255, 235, 255, 255))
    Put-Dot $g (Get-C 255 '#F4FFFF') ($cx - 14) ($cy - 14) 28 28
}
$acPlates = @(
    @{ pts = @(4, 54, 102, 54, 114, 66, 114, 182, 102, 194, 4, 194); cx = 59; t = 'CPU'; m = 0 },
    @{ pts = @(316, 54, 218, 54, 206, 66, 206, 182, 218, 194, 316, 194); cx = 261; t = 'GPU'; m = 1 }
)
$acUi = {
    param($g)
    foreach ($pl in $acPlates) {
        Put-Poly $g ([Drawing.Color]::FromArgb(190, 26, 5, 8)) ([single[]]$pl.pts)
        Put-Outline $g (Get-C 255 '#E8B84A') 1.6 ([single[]]$pl.pts)
        Put-Fill $g '#E8B84A' 255 ($pl.cx - 26) 86 52 1.5
        Put-Text $g $pl.t 'Segoe UI' 11 (Get-C 255 '#E8B84A') $pl.cx 72
    }
    $bp = [single[]]@(4, 202, 304, 202, 316, 212, 316, 236, 16, 236, 4, 226)
    Put-Poly $g ([Drawing.Color]::FromArgb(205, 26, 5, 8)) $bp; Put-Outline $g (Get-C 255 '#E8B84A') 1.4 $bp
    Put-Fill $g '#E8B84A' 140 20 46 280 1
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#E8B84A') 17 219.5 'L'
    Put-Text $g 'FAN' 'Segoe UI' 10 (Get-C 255 '#E8B84A') 152 219.5 'L'
}
$acEl = {
    Add-Clock 160 24 25 '#FFFFFF' 52 25 11 '#E8B84A' 272 24 14 '#FFFFFF'
    foreach ($pl in $acPlates) {
        Add-S $pl.cx 122 $pl.m 1 28 '#FFFFFF'
        Add-S $pl.cx 166 $pl.m 2 18 '#FFD88A'
    }
    Add-S 84 219 2 2 15 '#FFFFFF'
    Add-S 246 219 5 1 14 '#FFFFFF'
}
Build-Theme 'ArmorCore' $YH 134 $acUi $acEl $acBg 0.22

# =====================================================================
# 27. COMIC POP (comic-book page)
# =====================================================================
$cpLeft = [single[]]@(5, 52, 163, 52, 151, 191, 5, 191)
$cpRight = [single[]]@(170, 52, 315, 52, 315, 191, 158, 191)
function Get-PolyPath([single[]]$xy) {
    $path = New-Object Drawing.Drawing2D.GraphicsPath
    $pts = New-Object 'Collections.Generic.List[Drawing.PointF]'
    for ($i = 0; $i -lt $xy.Length; $i += 2) { $pts.Add((New-P $xy[$i] $xy[$i + 1])) }
    $path.AddPolygon($pts.ToArray()); $path
}
$cpLayer = New-Layer
$pg3 = $cpLayer.g
$pg3.Clear((Get-C 255 '#FFD400'))
for ($yy = 3; $yy -lt $H; $yy += 7) { for ($xx = 3 + $(if (($yy - 3) / 7 % 2) { 3.5 } else { 0 }); $xx -lt $W; $xx += 7) { $ds = 1 + 3.4 * $xx / $W; Put-Dot $pg3 (Get-C 255 '#FF9A00') ($xx - $ds / 2) ($yy - $ds / 2) $ds $ds } }
foreach ($pn in @(@($cpLeft, '#E3242B', '#B5121B'), @($cpRight, '#1E5BD8', '#143F9E'))) {
    $path = Get-PolyPath $pn[0]
    $pg3.SetClip($path)
    Put-Fill $pg3 $pn[1] 255 0 50 $W 144
    for ($yy = 54; $yy -lt 194; $yy += 6) { for ($xx = 2 + $(if (($yy - 54) / 6 % 2) { 3 } else { 0 }); $xx -lt $W; $xx += 6) { $ds = 0.6 + 3.2 * ($yy - 52) / 140; Put-Dot $pg3 (Get-C 255 $pn[2]) ($xx - $ds / 2) ($yy - $ds / 2) $ds $ds } }
    $pg3.ResetClip(); $path.Dispose()
}
$pg3.Dispose()
$cpFrame = New-Layer
$fg3 = $cpFrame.g
$blk = Get-C 255 '#111111'
Put-Outline $fg3 $blk 4 $cpLeft; Put-Outline $fg3 $blk 4 $cpRight
Put-Outline $fg3 $blk 4 ([single[]]@(5, 5, 315, 5, 315, 45, 5, 45))
Put-Outline $fg3 $blk 4 ([single[]]@(5, 198, 315, 198, 315, 235, 5, 235))
$fg3.Dispose()
$cpBursts = @(@{ cx = 40; cy = 76; p = 0.0 }, @{ cx = 204; cy = 76; p = 0.5 })
$cpBg = {
    param($g, $t)
    $g.DrawImageUnscaled($cpLayer.bmp, 0, 0)
    $pi = 0
    foreach ($pn in @($cpLeft, $cpRight)) {
        $path = Get-PolyPath $pn
        $g.SetClip($path)
        $rcx = if ($pi -eq 0) { 80 } else { 240 }; $dir = if ($pi -eq 0) { 1 } else { -1 }
        for ($i = 0; $i -lt 12; $i++) {
            $a0 = $dir * $TAU * $t / 12 * 1 + $TAU * $i / 12 + $dir * $TAU * $t * 0
            $a0 = $TAU * $i / 12 + $dir * $TAU * $t / 12
            Put-Poly $g ([Drawing.Color]::FromArgb(46, 255, 255, 255)) @($rcx, 124, ($rcx + 220 * [Math]::Cos($a0)), (124 + 220 * [Math]::Sin($a0)), ($rcx + 220 * [Math]::Cos($a0 + 0.26)), (124 + 220 * [Math]::Sin($a0 + 0.26)))
        }
        $g.ResetClip(); $path.Dispose(); $pi++
    }
    $g.DrawImageUnscaled($cpFrame.bmp, 0, 0)
    foreach ($b in $cpBursts) {
        $sc = 1 + 0.09 * [Math]::Sin($TAU * (4 * $t + $b.p))
        $xy = Get-Burst $b.cx $b.cy (30 * $sc) (20 * $sc) 12 (0.25 * [Math]::Sin($TAU * (2 * $t + $b.p)))
        Put-Poly $g (Get-C 255 '#111111') (Get-Burst ($b.cx + 2) ($b.cy + 3) (30 * $sc) (20 * $sc) 12 (0.25 * [Math]::Sin($TAU * (2 * $t + $b.p))))
        Put-Poly $g (Get-C 255 '#FFE600') $xy; Put-Outline $g (Get-C 255 '#111111') 2 $xy
    }
    # small accent stars popping in the corners
    foreach ($st in @(@(140, 176, 0.0), @(300, 66, 0.33), @(180, 178, 0.66))) {
        $v = [Math]::Max(0.0, [Math]::Sin($TAU * (3 * $t + $st[2])))
        if ($v -gt 0.05) { $xy2 = Get-Burst $st[0] $st[1] (9 * $v) (3.5 * $v) 4 0; Put-Poly $g $white $xy2; Put-Outline $g (Get-C 255 '#111111') 1.2 $xy2 }
    }
}
$cpUi = {
    param($g)
    Put-TextR $g 'CPU' 'Impact' 13 (Get-C 255 '#111111') 40 77
    Put-TextR $g 'GPU' 'Impact' 13 (Get-C 255 '#111111') 204 77
    Put-TextR $g 'RAM' 'Impact' 12 (Get-C 255 '#111111') 30 217
    Put-TextR $g 'FAN' 'Impact' 12 (Get-C 255 '#111111') 172 217
}
$cpEl = {
    Add-Clock 74 25 27 '#111111' 190 26 11 '#C0121B' 276 25 15 '#111111'
    Add-S 88 127 0 1 34 '#FFFFFF';  Add-S 80 169 0 2 21 '#FFE600'
    Add-S 246 127 1 1 34 '#FFFFFF'; Add-S 236 169 1 2 21 '#FFE600'
    Add-S 92 217 2 2 16 '#111111'
    Add-S 250 217 5 1 14 '#111111'
}
Build-Theme 'ComicPop' $YH 134 $cpUi $cpEl $cpBg 0.1

# =====================================================================
# 28. WEB CITY (night skyline, webs, a spider on its thread)
# =====================================================================
$rndB = New-Object Random(62)
$wbLayer = New-Layer
$wg = $wbLayer.g
Put-VGrad $wg 0 $H @('#070B26', '#231044', '#8C1E3C', '#0A0612') ([single[]]@(0, 0.5, 0.86, 1))
Put-Blob $wg 60 96 60 60 (Get-C 130 '#C8D4FF'); Put-Dot $wg (Get-C 255 '#EEF0FF') 42 78 36 36
$wg.SmoothingMode = 'None'; $wg.PixelOffsetMode = 'None'
$wbBlink = New-Object Collections.ArrayList
$bx = -4
while ($bx -lt $W) {
    $bw = $rndB.Next(22, 44); $bh = $rndB.Next(50, 130)
    Put-Fill $wg '#0A0716' 255 $bx (216 - $bh) $bw $bh
    for ($wy = 216 - $bh + 6; $wy -lt 208; $wy += 9) {
        for ($wx = $bx + 4; $wx -lt $bx + $bw - 5; $wx += 7) {
            $roll = $rndB.Next(10)
            if ($roll -lt 3) { Put-Fill $wg (@('#FFD86B', '#FF8A6B', '#8AB4FF')[$rndB.Next(0, 3)]) 255 $wx $wy 4 5 }
            elseif ($roll -eq 3) { [void]$wbBlink.Add(@{ x = $wx; y = $wy; k = $rndB.Next(1, 6); p = $rndB.NextDouble() }) }
        }
    }
    $bx += $bw + $rndB.Next(1, 6)
}
Put-Fill $wg '#06040C' 255 0 216 $W 24
$wg.SmoothingMode = 'AntiAlias'; $wg.PixelOffsetMode = 'HighQuality'
$wg.Dispose()
$wbWebs = @(@{ ox = 322; oy = -2; a0 = 96; a1 = 174; n = 7; len = 150; rings = @(28, 52, 78, 104, 130) }, @{ ox = -2; oy = 242; a0 = 276; a1 = 354; n = 5; len = 74; rings = @(22, 42, 62) })
$wbWeb = New-Layer
$bg2 = $wbWeb.g
$wpen = New-Object Drawing.Pen([Drawing.Color]::FromArgb(185, 255, 255, 255), 1)
foreach ($wb in $wbWebs) {
    $angs = 0..($wb.n - 1) | ForEach-Object { ($wb.a0 + ($wb.a1 - $wb.a0) * $_ / ($wb.n - 1)) * [Math]::PI / 180 }
    foreach ($a in $angs) { $bg2.DrawLine($wpen, [single]$wb.ox, [single]$wb.oy, [single]($wb.ox + $wb.len * [Math]::Cos($a)), [single]($wb.oy + $wb.len * [Math]::Sin($a))) }
    foreach ($rr in $wb.rings) {
        for ($i = 0; $i -lt $wb.n - 1; $i++) {
            $x1 = $wb.ox + $rr * [Math]::Cos($angs[$i]); $y1 = $wb.oy + $rr * [Math]::Sin($angs[$i])
            $x2 = $wb.ox + $rr * [Math]::Cos($angs[$i + 1]); $y2 = $wb.oy + $rr * [Math]::Sin($angs[$i + 1])
            $am = ($angs[$i] + $angs[$i + 1]) / 2
            $mx = $wb.ox + $rr * 0.86 * [Math]::Cos($am); $my = $wb.oy + $rr * 0.86 * [Math]::Sin($am)
            $bg2.DrawBezier($wpen, [single]$x1, [single]$y1, [single]$mx, [single]$my, [single]$mx, [single]$my, [single]$x2, [single]$y2)
        }
    }
}
$wpen.Dispose(); $bg2.Dispose()
$wbClouds = 1..3 | ForEach-Object { @{ x0 = $rndB.NextDouble(); y = $rndB.Next(60, 130); rx = $rndB.Next(50, 80); ry = $rndB.Next(5, 9) } }
$wbBg = {
    param($g, $t)
    $g.DrawImageUnscaled($wbLayer.bmp, 0, 0)
    foreach ($c in $wbClouds) { Put-Blob $g ((Get-Frac ($c.x0 + $t)) * ($W + 2 * $c.rx) - $c.rx) $c.y $c.rx $c.ry (Get-C 90 '#8A6CB8') }
    foreach ($b in $wbBlink) { if ([Math]::Sin($TAU * ($b.k * $t + $b.p)) -gt 0) { Put-Fill $g '#FFD86B' 255 $b.x $b.y 4 5 } }
    $g.DrawImageUnscaled($wbWeb.bmp, 0, 0)
    # glints running along the big web
    for ($i = 0; $i -lt 3; $i++) {
        $a = (96 + 78 * (($i * 2 + 1) / 6.0)) * [Math]::PI / 180
        $d = (Get-Frac (2 * $t + $i / 3.0)) * 150
        Put-Blob $g (322 + $d * [Math]::Cos($a)) (-2 + $d * [Math]::Sin($a)) 5 5 ([Drawing.Color]::FromArgb(255, 255, 255, 255))
    }
    # spider on a thread
    $sy = 22 + 9 * [Math]::Sin($TAU * 2 * $t)
    $sx = 172
    Put-Line $g ([Drawing.Color]::FromArgb(200, 255, 255, 255)) 1 $sx 0 $sx $sy
    $sc2 = Get-C 255 '#0A0612'; $leg = 1.5 * [Math]::Sin($TAU * 8 * $t)
    foreach ($sd in -1, 1) {
        for ($i = 0; $i -lt 4; $i++) {
            $ly = $sy + 1 + $i * 2
            Put-Line $g $sc2 1.2 $sx $ly ($sx + $sd * 6) ($ly - 4 + $i * 2 + $leg * $(if ($i % 2) { 1 } else { -1 }))
            Put-Line $g $sc2 1.2 ($sx + $sd * 6) ($ly - 4 + $i * 2 + $leg * $(if ($i % 2) { 1 } else { -1 })) ($sx + $sd * 9) ($ly + $i * 2.4)
        }
    }
    Put-Dot $g $sc2 ($sx - 4) ($sy + 2) 8 9; Put-Dot $g $sc2 ($sx - 2.5) ($sy - 2) 5 5
    Put-Dot $g (Get-C 255 '#E3242B') ($sx - 1.5) ($sy + 4.5) 3 3
}
$wbRows = @(@{ y = 50; t = 'CPU'; a = '#FF4D57'; m = 0 }, @{ y = 124; t = 'GPU'; a = '#5A92FF'; m = 1 })
$wbUi = {
    param($g)
    $ft = [Drawing.Color]::FromArgb(150, 8, 6, 24); $fb = [Drawing.Color]::FromArgb(190, 4, 3, 14)
    foreach ($r in $wbRows) {
        $path = New-RR 6 $r.y 308 68 12
        $fill = New-Object Drawing.Drawing2D.LinearGradientBrush((New-P 0 ($r.y - 1)), (New-P 0 ($r.y + 69)), $ft, $fb); $g.FillPath($fill, $path); $fill.Dispose()
        $glow = New-Object Drawing.Pen((Get-C 70 $r.a), 5); $g.DrawPath($glow, $path); $glow.Dispose()
        $pen = New-Object Drawing.Pen((Get-C 255 $r.a), 1.6); $g.DrawPath($pen, $path); $pen.Dispose(); $path.Dispose()
        Put-Text $g $r.t 'Segoe UI' 15 (Get-C 255 $r.a) 16 ($r.y + 35) 'L'
    }
    Put-Panel $g 6 200 308 34 9 $ft $fb $edge $null
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#FF4D57') 15 217.5 'L'
    Put-Text $g 'FAN' 'Segoe UI' 10 (Get-C 255 '#5A92FF') 150 217.5 'L'
}
$wbEl = {
    Add-El 1 2 66 24 0 0 26 '#FFFFFF' '18:04' '18:04'
    Add-El 3 3 262 26 0 0 16 '#FFFFFF' '12/05' '12/05'
    foreach ($r in $wbRows) {
        Add-S 148 ($r.y + 34) $r.m 1 34 '#FFFFFF'
        Add-S 266 ($r.y + 35) $r.m 2 21 $r.a
    }
    Add-S 82 217 2 2 16 '#FFFFFF'
    Add-S 244 217 5 1 15 '#FFFFFF'
}
Build-Theme 'WebCity' $YH 134 $wbUi $wbEl $wbBg 0.3

# =====================================================================
# 29. COSMIC GEMS (six gems orbiting in deep space)
# =====================================================================
$rndY = New-Object Random(616)
$cgStars = 1..90 | ForEach-Object { @{ x = $rndY.Next(0, $W); y = $rndY.Next(0, $H); s = 0.8 + $rndY.NextDouble() * 1.4; k = $rndY.Next(1, 5); p = $rndY.NextDouble() } }
$cgGems = '#B45CFF', '#4D8BFF', '#FF4D5E', '#FF9F3D', '#4DFF88', '#FFE14D'
$cgBg = {
    param($g, $t)
    $base = New-Object Drawing.Drawing2D.LinearGradientBrush((New-P 0 -1), (New-P $W ($H + 1)), (Get-C 255 '#04020C'), (Get-C 255 '#170A34'))
    $g.FillRectangle($base, 0, 0, $W, $H); $base.Dispose()
    Put-Blob $g (160 + 70 * [Math]::Cos($TAU * $t)) (120 + 40 * [Math]::Sin($TAU * $t)) 170 120 (Get-C 80 '#7A2BFF')
    Put-Blob $g (160 - 80 * [Math]::Cos($TAU * $t)) (130 - 50 * [Math]::Sin($TAU * $t)) 150 100 (Get-C 60 '#FF2E93')
    Put-Blob $g 160 122 110 70 (Get-C 50 '#FFD27A')
    foreach ($s in $cgStars) { Put-Dot $g ([Drawing.Color]::FromArgb([int](60 + 190 * (0.5 + 0.5 * [Math]::Sin($TAU * ($s.k * $t + $s.p)))), 255, 255, 255)) $s.x $s.y $s.s $s.s }
    $op = New-Object Drawing.Pen((Get-C 60 '#FFD27A'), 1); $g.DrawEllipse($op, 12, 28, 296, 188); $op.Dispose()
    for ($i = 0; $i -lt 6; $i++) {
        $hex = $cgGems[$i]
        for ($tr = 6; $tr -ge 1; $tr--) {
            $a = $TAU * ($t + $i / 6.0) - $tr * 0.045
            Put-Dot $g (Get-C ([int](150 - 22 * $tr)) $hex) (160 + 148 * [Math]::Cos($a) - 2) (122 + 94 * [Math]::Sin($a) - 2) 4 4
        }
        $a = $TAU * ($t + $i / 6.0)
        $gx = 160 + 148 * [Math]::Cos($a); $gy = 122 + 94 * [Math]::Sin($a)
        $gs = 1.0 + 0.25 * [Math]::Sin($a)
        Put-Blob $g $gx $gy (20 * $gs) (20 * $gs) (Get-C 210 $hex)
        $hp2 = [single[]]@($gx, ($gy - 10 * $gs), ($gx + 8 * $gs), ($gy - 4.5 * $gs), ($gx + 8 * $gs), ($gy + 4.5 * $gs), $gx, ($gy + 10 * $gs), ($gx - 8 * $gs), ($gy + 4.5 * $gs), ($gx - 8 * $gs), ($gy - 4.5 * $gs))
        Put-Poly $g (Get-C 255 $hex) $hp2
        Put-Poly $g ([Drawing.Color]::FromArgb(130, 255, 255, 255)) @($gx, ($gy - 10 * $gs), ($gx + 8 * $gs), ($gy - 4.5 * $gs), $gx, ($gy - 1 * $gs), ($gx - 8 * $gs), ($gy - 4.5 * $gs))
        Put-Outline $g ([Drawing.Color]::FromArgb(170, 255, 255, 255)) 1 $hp2
    }
}
$cgUi = {
    param($g)
    Put-Panel $g 100 5 120 38 19 ([Drawing.Color]::FromArgb(200, 8, 5, 22)) ([Drawing.Color]::FromArgb(225, 4, 2, 12)) (Get-C 170 '#FFD27A') $null
    Put-Text $g 'CPU' 'Segoe UI' 14 (Get-C 255 '#D9C8FF') 84 72
    Put-Text $g 'GPU' 'Segoe UI' 14 (Get-C 255 '#FFD9A8') 236 72
    Put-Panel $g 6 202 308 33 9 ([Drawing.Color]::FromArgb(185, 8, 5, 22)) ([Drawing.Color]::FromArgb(215, 4, 2, 12)) (Get-C 130 '#FFD27A') $null
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#D9C8FF') 15 219 'L'
    Put-Text $g 'FAN' 'Segoe UI' 10 (Get-C 255 '#FFD9A8') 150 219 'L'
}
$cgEl = {
    Add-Clock 160 24 22 '#FFFFFF' 50 25 12 '#D9C8FF' 272 24 15 '#FFD9A8'
    Add-S 84 114 0 1 37 '#FFFFFF';  Add-S 84 161 0 2 23 '#D9C8FF'
    Add-S 236 114 1 1 37 '#FFFFFF'; Add-S 236 161 1 2 23 '#FFD9A8'
    Add-S 82 219 2 2 16 '#FFFFFF'
    Add-S 244 219 5 1 15 '#FFFFFF'
}
Build-Theme 'CosmicGems' $YH 134 $cgUi $cgEl $cgBg 0.05
