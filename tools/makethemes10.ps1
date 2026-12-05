param(
    [string]$OutDir,
    [int]$Frames = 240,
    [string]$Only = '',
    [string]$LibDir = $PSScriptRoot
)
# Dark-city / speed / energy / sunrise themes (original artwork). Loads helpers from the earlier scripts.
$myOnly10 = $Only
. (Join-Path $LibDir 'makethemes9.ps1') -OutDir $OutDir -Frames $Frames -Only '__none__' -LibDir $LibDir
$Only = $myOnly10

# =====================================================================
# 30. GOTHIC NIGHT (dark city, searchlight, bats)
# =====================================================================
$rndN = New-Object Random(1939)
$gnSky = New-Layer
Put-VGrad $gnSky.g 0 $H @('#04060C', '#0F1826', '#243246') ([single[]]@(0, 0.5, 1))
Put-Blob $gnSky.g 252 128 44 44 (Get-C 130 '#C8D4E8'); Put-Dot $gnSky.g (Get-C 255 '#DDE4F0') 238 114 28 28
$gnSky.g.Dispose()
$gnCity = New-Layer
$ng = $gnCity.g
$gnBlink = New-Object Collections.ArrayList
$bx = -6
while ($bx -lt $W) {
    $bw = $rndN.Next(16, 34); $bh = $rndN.Next(34, 96)
    Put-Fill $ng '#06080D' 255 $bx (200 - $bh) $bw $bh
    $kind = $rndN.Next(3)
    if ($kind -eq 0) { Put-Poly $ng (Get-C 255 '#06080D') @($bx, (200 - $bh), ($bx + $bw / 2), (200 - $bh - $bw * 0.9), ($bx + $bw), (200 - $bh)); Put-Line $ng (Get-C 255 '#06080D') 1 ($bx + $bw / 2) (200 - $bh - $bw * 0.9) ($bx + $bw / 2) (200 - $bh - $bw * 0.9 - 9) }
    elseif ($kind -eq 1) { Put-Fill $ng '#06080D' 255 ($bx + 3) (200 - $bh - 6) ($bw - 6) 6; Put-Fill $ng '#06080D' 255 ($bx + $bw / 2 - 1) (200 - $bh - 16) 2 10 }
    for ($wy = 200 - $bh + 6; $wy -lt 194; $wy += 9) {
        for ($wx = $bx + 4; $wx -lt $bx + $bw - 4; $wx += 6) {
            $roll = $rndN.Next(12)
            if ($roll -lt 2) { Put-Fill $ng '#FFD23F' 255 $wx $wy 2 4 }
            elseif ($roll -eq 2) { [void]$gnBlink.Add(@{ x = $wx; y = $wy; k = $rndN.Next(1, 5); p = $rndN.NextDouble() }) }
        }
    }
    $bx += $bw + $rndN.Next(0, 4)
}
Put-Fill $ng '#04060A' 255 0 198 $W 42
$ng.Dispose()
$gnClouds = 1..6 | ForEach-Object { @{ x0 = $rndN.NextDouble(); y = $rndN.Next(92, 140); rx = $rndN.Next(50, 90); ry = $rndN.Next(8, 16) } }
$gnBats = 1..6 | ForEach-Object { @{ x0 = $rndN.NextDouble(); y = $rndN.Next(96, 150); k = $(if ($_ % 2) { 1 } else { 2 }); p = $rndN.NextDouble(); s = 0.8 + $rndN.NextDouble() * 0.7 } }
$gnRain = 1..60 | ForEach-Object { @{ x = $rndN.Next(0, $W + 40); p = $rndN.NextDouble(); k = $rndN.Next(2, 5); len = $rndN.Next(7, 13) } }
$gnBg = {
    param($g, $t)
    $g.DrawImageUnscaled($gnSky.bmp, 0, 0)
    foreach ($c in $gnClouds) { Put-Blob $g ((Get-Frac ($c.x0 + $t)) * ($W + 2 * $c.rx) - $c.rx) $c.y $c.rx $c.ry (Get-C 190 '#34425A') }
    # searchlight
    $ang = (-58 + 16 * [Math]::Sin($TAU * $t)) * [Math]::PI / 180
    $ox = 46; $oy = 190; $ex = $ox + 150 * [Math]::Cos($ang); $ey = $oy + 150 * [Math]::Sin($ang)
    $pxn = -[Math]::Sin($ang); $pyn = [Math]::Cos($ang)
    Put-Poly $g ([Drawing.Color]::FromArgb(52, 255, 244, 190)) @(($ox - 2 * $pxn), ($oy - 2 * $pyn), ($ex - 20 * $pxn), ($ey - 20 * $pyn), ($ex + 20 * $pxn), ($ey + 20 * $pyn), ($ox + 2 * $pxn), ($oy + 2 * $pyn))
    Put-Blob $g $ex $ey 30 24 ([Drawing.Color]::FromArgb(190, 255, 244, 190))
    foreach ($b in $gnBats) {
        $x = (Get-Frac ($b.x0 + $b.k * $t)) * ($W + 40) - 20
        $y = $b.y + 6 * [Math]::Sin($TAU * (2 * $t + $b.p))
        $dy = 4 * $b.s * [Math]::Sin($TAU * (8 * $t + $b.p)); $s = $b.s
        Put-Poly $g (Get-C 255 '#020305') @(($x - 9 * $s), ($y - $dy), ($x - 4 * $s), ($y + 1), ($x - 2 * $s), ($y - 2 * $s), $x, ($y + 1), ($x + 2 * $s), ($y - 2 * $s), ($x + 4 * $s), ($y + 1), ($x + 9 * $s), ($y - $dy), ($x + 4 * $s), ($y + 4 * $s), $x, ($y + 3 * $s), ($x - 4 * $s), ($y + 4 * $s))
    }
    $g.DrawImageUnscaled($gnCity.bmp, 0, 0)
    foreach ($b in $gnBlink) { if ([Math]::Sin($TAU * ($b.k * $t + $b.p)) -gt 0) { Put-Fill $g '#FFD23F' 255 $b.x $b.y 2 4 } }
    foreach ($r in $gnRain) {
        $y = (Get-Frac ($r.k * $t + $r.p)) * ($H + 30) - 15
        $x = $r.x - 0.2 * $y
        Put-Line $g ([Drawing.Color]::FromArgb(70, 190, 210, 240)) 1 $x $y ($x - 0.2 * $r.len) ($y + $r.len)
    }
}
$gnCards = @(@{ x = 6; t = 'CPU'; a = '#FFD23F'; m = 0 }, @{ x = 163; t = 'GPU'; a = '#9FC0F0'; m = 1 })
$gnUi = {
    param($g)
    $ft = [Drawing.Color]::FromArgb(165, 6, 9, 16); $fb = [Drawing.Color]::FromArgb(200, 3, 5, 9)
    foreach ($c in $gnCards) {
        Put-Panel $g $c.x 6 151 80 10 $ft $fb (Get-C 150 $c.a) (Get-C 255 $c.a)
        Put-Chip $g $c.t $c.a ($c.x + 9) 14 42 18 9.5 '#06080D'
    }
    Put-Panel $g 6 201 308 35 8 ([Drawing.Color]::FromArgb(215, 6, 9, 16)) ([Drawing.Color]::FromArgb(235, 3, 5, 9)) (Get-C 150 '#FFD23F') $null
    Put-Fill $g '#FFD23F' 110 114 208 1 21; Put-Fill $g '#FFD23F' 110 196 208 1 21
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#FFD23F') 206 219 'L'
}
$gnEl = {
    Add-El 1 2 60 218 0 0 26 '#FFFFFF' '18:04' '18:04'
    Add-El 3 3 155 219 0 0 16 '#FFD23F' '12/05' '12/05'
    foreach ($c in $gnCards) {
        Add-S ($c.x + 110) 23 $c.m 2 17 $c.a
        Add-S ($c.x + 75) 59 $c.m 1 32 '#FFFFFF'
    }
    Add-S 274 219 2 2 16 '#FFFFFF'
}
Build-Theme 'GothicNight' $YH 134 $gnUi $gnEl $gnBg 0.12

# =====================================================================
# 31. SPEED STORM (lightning and speed lines)
# =====================================================================
$rndE2 = New-Object Random(1956)
$ssStreaks = 1..56 | ForEach-Object { @{ x0 = $rndE2.NextDouble(); y = $rndE2.Next(-40, $H + 40); len = $rndE2.Next(30, 120); k = $rndE2.Next(2, 6); hex = @('#FFD400', '#FFFFFF', '#FF8A1F')[$rndE2.Next(0, 3)]; al = $rndE2.Next(70, 190) } }
$ssBolts = 0..7 | ForEach-Object {
    $pts = New-Object 'Collections.Generic.List[Drawing.PointF]'
    $x = $rndE2.Next(10, 310); $y = -4
    $pts.Add((New-P $x $y))
    while ($y -lt $H + 4) { $y += $rndE2.Next(14, 34); $x += $rndE2.Next(-30, 31); $pts.Add((New-P $x $y)) }
    , $pts.ToArray()
}
$ssBg = {
    param($g, $t)
    $base = New-Object Drawing.Drawing2D.LinearGradientBrush((New-P 0 -1), (New-P $W ($H + 1)), (Get-C 255 '#3A0408'), (Get-C 255 '#080002'))
    $g.FillRectangle($base, 0, 0, $W, $H); $base.Dispose()
    Put-Blob $g (160 + 120 * [Math]::Cos($TAU * $t)) 120 150 120 (Get-C 80 '#FF3A1F')
    $g.TranslateTransform(160, 120); $g.RotateTransform(-9); $g.TranslateTransform(-160, -120)
    foreach ($s in $ssStreaks) {
        $x = (Get-Frac ($s.x0 + $s.k * $t)) * ($W + 2 * $s.len + 80) - $s.len - 40
        $c1 = Get-C $s.al $s.hex
        $br = New-Object Drawing.Drawing2D.LinearGradientBrush((New-P ($x - $s.len - 1) 0), (New-P ($x + 1) 0), [Drawing.Color]::FromArgb(0, $c1.R, $c1.G, $c1.B), $c1)
        $g.FillRectangle($br, [single]($x - $s.len), [single]$s.y, [single]$s.len, 2); $br.Dispose()
    }
    $g.ResetTransform()
    for ($i = 0; $i -lt 8; $i++) {
        $u = Get-Frac ($t * 2 - $i / 8.0)
        if ($u -lt 0.07) {
            $al = 1 - $u / 0.07
            $glow = New-Object Drawing.Pen([Drawing.Color]::FromArgb([int](110 * $al), 255, 212, 0), 7); $glow.LineJoin = 'Round'
            $g.DrawLines($glow, $ssBolts[$i]); $glow.Dispose()
            $core = New-Object Drawing.Pen([Drawing.Color]::FromArgb([int](255 * $al), 255, 255, 235), 1.8); $core.LineJoin = 'Round'
            $g.DrawLines($core, $ssBolts[$i]); $core.Dispose()
            Put-Fill $g '#FFE9A0' ([int](34 * $al)) 0 0 $W $H
        }
    }
}
$ssRows = @(@{ y = 50; t = 'CPU'; m = 0 }, @{ y = 124; t = 'GPU'; m = 1 })
$ssUi = {
    param($g)
    foreach ($r in $ssRows) {
        $pts = [single[]]@(18, $r.y, 314, $r.y, 302, ($r.y + 68), 6, ($r.y + 68))
        Put-Poly $g ([Drawing.Color]::FromArgb(185, 22, 2, 4)) $pts
        Put-Outline $g (Get-C 70 '#FFD400') 5 $pts; Put-Outline $g (Get-C 255 '#FFD400') 1.6 $pts
        Put-Text $g $r.t 'Segoe UI' 15 (Get-C 255 '#FFD400') 24 ($r.y + 35) 'L'
    }
    $bp = [single[]]@(12, 200, 314, 200, 308, 235, 6, 235)
    Put-Poly $g ([Drawing.Color]::FromArgb(205, 22, 2, 4)) $bp; Put-Outline $g (Get-C 200 '#FFD400') 1.2 $bp
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#FFD400') 20 218 'L'
    Put-Text $g 'FAN' 'Segoe UI' 10 (Get-C 255 '#FFD400') 152 218 'L'
}
$ssEl = {
    Add-Clock 66 24 26 '#FFFFFF' 178 25 11 '#FFD400' 272 24 15 '#FFFFFF'
    foreach ($r in $ssRows) {
        Add-S 152 ($r.y + 34) $r.m 1 34 '#FFFFFF'
        Add-S 264 ($r.y + 35) $r.m 2 21 '#FFD400'
    }
    Add-S 86 218 2 2 16 '#FFFFFF'
    Add-S 246 218 5 1 15 '#FFFFFF'
}
Build-Theme 'SpeedStorm' $YH 134 $ssUi $ssEl $ssBg 0.02

# =====================================================================
# 32. EMERALD RING (green energy waves)
# =====================================================================
$rndJ = New-Object Random(1959)
$erLayer = New-Layer
$eg = $erLayer.g
Put-VGrad $eg 0 $H @('#010A05', '#03180C', '#010A05') ([single[]]@(0, 0.5, 1))
$hexPen2 = New-Object Drawing.Pen((Get-C 34 '#39FF88'), 1)
$hr2 = 13; $hw2 = $hr2 * [Math]::Sqrt(3)
for ($row = -1; $row -lt 14; $row++) {
    for ($col = -1; $col -lt 16; $col++) {
        $hcx = $col * $hw2 + $(if ($row % 2) { $hw2 / 2 } else { 0 }); $hcy = $row * $hr2 * 1.5
        $pts = 0..5 | ForEach-Object { New-P ($hcx + $hr2 * [Math]::Cos([Math]::PI / 180 * (60 * $_ - 30))) ($hcy + $hr2 * [Math]::Sin([Math]::PI / 180 * (60 * $_ - 30))) }
        $eg.DrawPolygon($hexPen2, [Drawing.PointF[]]$pts)
    }
}
$hexPen2.Dispose(); $eg.Dispose()
$erParts = 1..46 | ForEach-Object { @{ r = $rndJ.Next(30, 190); k = $rndJ.Next(1, 3) * $(if ($rndJ.Next(2)) { 1 } else { -1 }); p = $rndJ.NextDouble(); k2 = $rndJ.Next(1, 4); s = 1.5 + $rndJ.NextDouble() * 2 } }
$erBg = {
    param($g, $t)
    $g.DrawImageUnscaled($erLayer.bmp, 0, 0)
    $pulse = 0.5 + 0.5 * [Math]::Sin($TAU * 2 * $t)
    Put-Blob $g 160 120 (120 + 20 * $pulse) (90 + 14 * $pulse) ([Drawing.Color]::FromArgb([int](110 + 50 * $pulse), 40, 255, 130))
    for ($i = 0; $i -lt 6; $i++) {
        $u = Get-Frac ($t + $i / 6.0)
        $r = 10 + $u * 220
        $pen = New-Object Drawing.Pen([Drawing.Color]::FromArgb([int](230 * (1 - $u)), 57, 255, 136), [single](1.5 + 4 * (1 - $u)))
        $g.DrawEllipse($pen, [single](160 - $r), [single](120 - $r * 0.8), [single](2 * $r), [single](1.6 * $r)); $pen.Dispose()
    }
    foreach ($p in $erParts) {
        $a = $TAU * ($p.k * $t + $p.p)
        $r = $p.r + 12 * [Math]::Sin($TAU * ($p.k2 * $t + $p.p))
        $x = 160 + $r * [Math]::Cos($a); $y = 120 + $r * 0.8 * [Math]::Sin($a)
        Put-Dot $g ([Drawing.Color]::FromArgb(60, 57, 255, 136)) ($x - $p.s) ($y - $p.s) (3 * $p.s) (3 * $p.s)
        Put-Dot $g ([Drawing.Color]::FromArgb(240, 200, 255, 220)) $x $y $p.s $p.s
    }
}
$erTiles = @(
    @{ x = 6;   y = 40;  t = 'CPU TEMP'; a = '#39FF88'; e = @(0, 1); pt = 34 },
    @{ x = 163; y = 40;  t = 'GPU TEMP'; a = '#C8FF3C'; e = @(1, 1); pt = 34 },
    @{ x = 6;   y = 122; t = 'CPU LOAD'; a = '#39FF88'; e = @(0, 2); pt = 32 },
    @{ x = 163; y = 122; t = 'GPU LOAD'; a = '#C8FF3C'; e = @(1, 2); pt = 32 }
)
$erUi = {
    param($g)
    foreach ($tile in $erTiles) {
        $path = New-RR $tile.x $tile.y 151 78 8
        $fill = New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(170, 1, 12, 6)); $g.FillPath($fill, $path); $fill.Dispose()
        $glow = New-Object Drawing.Pen((Get-C 70 $tile.a), 5); $g.DrawPath($glow, $path); $glow.Dispose()
        $pen = New-Object Drawing.Pen((Get-C 255 $tile.a), 1.6); $g.DrawPath($pen, $path); $pen.Dispose(); $path.Dispose()
        Put-Text $g $tile.t 'Segoe UI' 8 (Get-C 255 $tile.a) ($tile.x + 10) ($tile.y + 12) 'L'
    }
    Put-Panel $g 6 204 308 32 8 ([Drawing.Color]::FromArgb(185, 1, 12, 6)) ([Drawing.Color]::FromArgb(215, 0, 6, 3)) (Get-C 150 '#39FF88') $null
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#39FF88') 15 220.5 'L'
    Put-Text $g 'FAN' 'Segoe UI' 10 (Get-C 255 '#C8FF3C') 150 220.5 'L'
}
$erEl = {
    Add-Clock 60 20 24 '#FFFFFF' 172 21 11 '#39FF88' 272 20 15 '#C8FF3C'
    foreach ($tile in $erTiles) { Add-S ($tile.x + 75) ($tile.y + 47) $tile.e[0] $tile.e[1] $tile.pt '#FFFFFF' }
    Add-S 82 220 2 2 16 '#FFFFFF'
    Add-S 244 220 5 1 15 '#FFFFFF'
}
Build-Theme 'EmeraldRing' $YH 134 $erUi $erEl $erBg 0.1

# =====================================================================
# 33. METRO SUNRISE (art-deco city, sunburst, a streak across the sky)
# =====================================================================
$rndU = New-Object Random(1938)
$msSky = New-Layer
Put-VGrad $msSky.g 0 $H @('#12389E', '#3F86E8', '#FFC66B', '#FFE9A8') ([single[]]@(0, 0.45, 0.78, 1))
$msSky.g.Dispose()
$msCity = New-Layer
$ug = $msCity.g
$ug.SmoothingMode = 'None'; $ug.PixelOffsetMode = 'None'
foreach ($pass in 0, 1) {
    $hexB = if ($pass -eq 0) { '#2A4CA8' } else { '#0E1F4A' }
    $bx = if ($pass -eq 0) { -8 } else { -14 }
    while ($bx -lt $W) {
        $bw = $rndU.Next(20, 36); $bh = if ($pass -eq 0) { $rndU.Next(36, 60) } else { $rndU.Next(18, 44) }
        Put-Fill $ug $hexB 255 $bx (240 - $bh) $bw $bh
        Put-Fill $ug $hexB 255 ($bx + 4) (240 - $bh - 6) ($bw - 8) 6
        Put-Fill $ug $hexB 255 ($bx + 8) (240 - $bh - 11) ($bw - 16) 5
        if ($rndU.Next(2) -eq 0) { Put-Fill $ug $hexB 255 ($bx + $bw / 2 - 1) (240 - $bh - 24) 2 13 }
        for ($wy = 240 - $bh + 4; $wy -lt 236; $wy += 6) { for ($wx = $bx + 3; $wx -lt $bx + $bw - 3; $wx += 5) { if ($rndU.Next(3) -eq 0) { Put-Fill $ug '#FFE9A8' 210 $wx $wy 2 3 } } }
        $bx += $bw + $rndU.Next(0, 6)
    }
}
$ug.Dispose()
$msClouds = @(@{ x0 = 0.1; y = 118; sc = 1.0 }, @{ x0 = 0.55; y = 150; sc = 0.8 }, @{ x0 = 0.8; y = 100; sc = 1.1 })
$msBg = {
    param($g, $t)
    $g.DrawImageUnscaled($msSky.bmp, 0, 0)
    Put-Blob $g 160 200 170 130 (Get-C 190 '#FFF1B0')
    for ($i = 0; $i -lt 16; $i++) {
        $a = $TAU * $i / 16 + $TAU * $t / 16
        Put-Poly $g ([Drawing.Color]::FromArgb(44, 255, 255, 255)) @(160, 200, (160 + 320 * [Math]::Cos($a)), (200 + 320 * [Math]::Sin($a)), (160 + 320 * [Math]::Cos($a + 0.2)), (200 + 320 * [Math]::Sin($a + 0.2)))
    }
    Put-Dot $g (Get-C 255 '#FFF6CC') 118 158 84 84
    foreach ($cl in $msClouds) {
        $cx2 = (Get-Frac ($cl.x0 + $t)) * ($W + 120) - 60
        $cc = [Drawing.Color]::FromArgb(225, 255, 255, 255)
        Put-Dot $g $cc ($cx2 - 26 * $cl.sc) ($cl.y) (30 * $cl.sc) (16 * $cl.sc)
        Put-Dot $g $cc ($cx2 - 10 * $cl.sc) ($cl.y - 8 * $cl.sc) (30 * $cl.sc) (24 * $cl.sc)
        Put-Dot $g $cc ($cx2 + 6 * $cl.sc) ($cl.y) (30 * $cl.sc) (16 * $cl.sc)
    }
    # red-and-blue streak arcing over the city
    $prev = $null
    for ($j = 14; $j -ge 0; $j--) {
        $u = (Get-Frac ($t * 2 + 0.3)) * 1.5 - $j * 0.012
        if ($u -lt 0 -or $u -gt 1.2) { continue }
        $sx = -30 + 380 * $u; $sy = 196 - 96 * [Math]::Sin([Math]::PI * [Math]::Min(1.0, $u))
        if ($prev) {
            $al = [int](255 * (1 - $j / 15.0))
            Put-Line $g ([Drawing.Color]::FromArgb($al, 230, 40, 50)) 3 $prev[0] $prev[1] $sx $sy
            Put-Line $g ([Drawing.Color]::FromArgb($al, 40, 90, 220)) 1.6 $prev[0] ($prev[1] + 3) $sx ($sy + 3)
        }
        $prev = @($sx, $sy)
        if ($j -eq 0) { Put-Blob $g $sx $sy 7 7 ([Drawing.Color]::FromArgb(255, 255, 255, 255)) }
    }
    $g.DrawImageUnscaled($msCity.bmp, 0, 0)
}
$msCards = @(@{ x = 6; t = 'CPU'; a = '#FF6B6B'; m = 0 }, @{ x = 163; t = 'GPU'; a = '#FFD23F'; m = 1 })
$msUi = {
    param($g)
    $ft = [Drawing.Color]::FromArgb(150, 8, 22, 70); $fb = [Drawing.Color]::FromArgb(185, 5, 14, 48)
    Put-Panel $g 44 6 232 90 16 $ft $fb ([Drawing.Color]::FromArgb(110, 255, 255, 255)) $null
    foreach ($c in $msCards) {
        Put-Panel $g $c.x 102 151 78 12 $ft $fb (Get-C 150 $c.a) (Get-C 255 $c.a)
        Put-Chip $g $c.t $c.a ($c.x + 8) 110 42 18 9.5 '#0A1438'
    }
    Put-Panel $g 6 210 308 27 8 ([Drawing.Color]::FromArgb(190, 6, 14, 44)) ([Drawing.Color]::FromArgb(215, 4, 9, 30)) $edge $null
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#FF6B6B') 15 224 'L'
    Put-Text $g 'FAN' 'Segoe UI' 10 (Get-C 255 '#FFD23F') 150 224 'L'
}
$msEl = {
    Add-Clock 160 41 43 '#FFFFFF' 114 81 12 '#FFE9A8' 216 81 13 '#FFFFFF'
    foreach ($c in $msCards) {
        Add-S ($c.x + 110) 119 $c.m 2 16 $c.a
        Add-S ($c.x + 76) 154 $c.m 1 30 '#FFFFFF'
    }
    Add-S 82 224 2 2 15 '#FFFFFF'
    Add-S 244 224 5 1 14 '#FFFFFF'
}
Build-Theme 'MetroSunrise' $YH 134 $msUi $msEl $msBg 0.2
