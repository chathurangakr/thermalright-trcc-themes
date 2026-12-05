param(
    [string]$OutDir,
    [int]$Frames = 240,
    [string]$Only = '',
    [string]$LibDir = $PSScriptRoot
)
# Warp / rain / desert / circuit / lantern themes (original artwork). Loads helpers from the earlier scripts.
$myOnly11 = $Only
. (Join-Path $LibDir 'makethemes10.ps1') -OutDir $OutDir -Frames $Frames -Only '__none__' -LibDir $LibDir
$Only = $myOnly11

# =====================================================================
# 34. WARP DRIVE (stars streaking out of the centre)
# =====================================================================
$rndW = New-Object Random(2101)
$wdStars = 1..150 | ForEach-Object { @{ a = $rndW.NextDouble() * $TAU; k = $rndW.Next(1, 4); p = $rndW.NextDouble(); hex = @('#FFFFFF', '#9FE8FF', '#C9A8FF')[$rndW.Next(0, 3)] } }
$wdBg = {
    param($g, $t)
    Put-Fill $g '#02030C' 255 0 0 $W $H
    Put-Blob $g 160 120 190 150 (Get-C 120 '#1B2A8C')
    $pulse = 0.5 + 0.5 * [Math]::Sin($TAU * 3 * $t)
    Put-Blob $g 160 120 (46 + 10 * $pulse) (36 + 8 * $pulse) (Get-C 210 '#8FD8FF')
    foreach ($s in $wdStars) {
        $u = Get-Frac ($s.k * $t + $s.p)
        $r1 = 6 + 230 * $u * $u; $r0 = 6 + 230 * [Math]::Pow([Math]::Max(0, $u - 0.09), 2)
        $ca = [Math]::Cos($s.a); $sa = [Math]::Sin($s.a)
        Put-Line $g (Get-C ([int](40 + 215 * $u)) $s.hex) (0.6 + 2.2 * $u) (160 + $r0 * $ca) (120 + $r0 * 0.8 * $sa) (160 + $r1 * $ca) (120 + $r1 * 0.8 * $sa)
    }
}
$wdTiles = @(
    @{ x = 6;   y = 40;  t = 'CPU TEMP'; a = '#5CE1FF'; e = @(0, 1); pt = 34 },
    @{ x = 163; y = 40;  t = 'GPU TEMP'; a = '#C9A8FF'; e = @(1, 1); pt = 34 },
    @{ x = 6;   y = 122; t = 'CPU LOAD'; a = '#5CE1FF'; e = @(0, 2); pt = 32 },
    @{ x = 163; y = 122; t = 'GPU LOAD'; a = '#C9A8FF'; e = @(1, 2); pt = 32 }
)
$wdUi = {
    param($g)
    foreach ($tile in $wdTiles) {
        $path = New-RR $tile.x $tile.y 151 78 14
        $fill = New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(175, 3, 5, 22)); $g.FillPath($fill, $path); $fill.Dispose()
        $glow = New-Object Drawing.Pen((Get-C 70 $tile.a), 5); $g.DrawPath($glow, $path); $glow.Dispose()
        $pen = New-Object Drawing.Pen((Get-C 255 $tile.a), 1.6); $g.DrawPath($pen, $path); $pen.Dispose(); $path.Dispose()
        Put-Text $g $tile.t 'Segoe UI' 8 (Get-C 255 $tile.a) ($tile.x + 12) ($tile.y + 12) 'L'
    }
    Put-Panel $g 6 204 308 32 12 ([Drawing.Color]::FromArgb(190, 3, 5, 22)) ([Drawing.Color]::FromArgb(220, 1, 2, 12)) (Get-C 150 '#5CE1FF') $null
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#5CE1FF') 15 220.5 'L'
    Put-Text $g 'FAN' 'Segoe UI' 10 (Get-C 255 '#C9A8FF') 150 220.5 'L'
}
$wdEl = {
    Add-Clock 60 20 24 '#FFFFFF' 172 21 11 '#5CE1FF' 272 20 15 '#C9A8FF'
    foreach ($tile in $wdTiles) { Add-S ($tile.x + 75) ($tile.y + 47) $tile.e[0] $tile.e[1] $tile.pt '#FFFFFF' }
    Add-S 82 220 2 2 16 '#FFFFFF'
    Add-S 244 220 5 1 15 '#FFFFFF'
}
Build-Theme 'WarpDrive' $YH 134 $wdUi $wdEl $wdBg 0.1

# =====================================================================
# 35. RAINY WINDOW (city bokeh behind wet glass)
# =====================================================================
$rndR = New-Object Random(2202)
$rwLayer = New-Layer
Put-VGrad $rwLayer.g 0 $H @('#0A1220', '#14233A', '#0C1626') ([single[]]@(0, 0.55, 1))
$rwLayer.g.Dispose()
$rwBokeh = 1..34 | ForEach-Object { @{ x = $rndR.Next(0, $W); y = $rndR.Next(70, 215); r = $rndR.Next(9, 26); hex = @('#FFB347', '#FF5E7A', '#5CC8FF', '#FFE08A', '#8AFFC1', '#FF8A3D')[$rndR.Next(0, 6)]; k = $rndR.Next(1, 4); p = $rndR.NextDouble() } }
$rwDrops = 1..46 | ForEach-Object { @{ x = $rndR.Next(4, $W - 4); k = $rndR.Next(1, 4); p = $rndR.NextDouble(); len = $rndR.Next(18, 60); s = 2 + $rndR.NextDouble() * 2.4; wk = $rndR.Next(1, 4) } }
$rwBeads = 1..70 | ForEach-Object { @{ x = $rndR.Next(0, $W); y = $rndR.Next(0, $H); s = 1 + $rndR.NextDouble() * 1.8 } }
$rwBg = {
    param($g, $t)
    $g.DrawImageUnscaled($rwLayer.bmp, 0, 0)
    foreach ($b in $rwBokeh) {
        $al = [int](95 + 60 * [Math]::Sin($TAU * ($b.k * $t + $b.p)))
        Put-Dot $g (Get-C ([int]($al * 0.55)) $b.hex) ($b.x - $b.r) ($b.y - $b.r) (2 * $b.r) (2 * $b.r)
        Put-Blob $g $b.x $b.y ($b.r * 1.5) ($b.r * 1.5) (Get-C $al $b.hex)
    }
    foreach ($b in $rwBeads) { Put-Dot $g ([Drawing.Color]::FromArgb(70, 210, 230, 255)) $b.x $b.y $b.s $b.s }
    foreach ($d in $rwDrops) {
        $y = (Get-Frac ($d.k * $t + $d.p)) * ($H + 80) - 20
        $x = $d.x + 2.5 * [Math]::Sin($TAU * ($d.wk * $t + $d.p))
        Put-Line $g ([Drawing.Color]::FromArgb(46, 200, 225, 255)) ($d.s * 0.7) $d.x ($y - $d.len) $x $y
        Put-Dot $g ([Drawing.Color]::FromArgb(150, 190, 220, 255)) ($x - $d.s) ($y - $d.s) (2 * $d.s) (2.5 * $d.s)
        Put-Dot $g ([Drawing.Color]::FromArgb(235, 255, 255, 255)) ($x - $d.s * 0.5) ($y - $d.s * 0.5) ($d.s * 0.8) ($d.s * 0.8)
    }
}
$rwCards = @(@{ x = 6; t = 'CPU'; a = '#FFB347'; m = 0 }, @{ x = 163; t = 'GPU'; a = '#5CC8FF'; m = 1 })
$rwUi = {
    param($g)
    $ft = [Drawing.Color]::FromArgb(160, 8, 14, 26); $fb = [Drawing.Color]::FromArgb(200, 5, 9, 18)
    foreach ($c in $rwCards) {
        Put-Panel $g $c.x 6 151 84 14 $ft $fb (Get-C 150 $c.a) (Get-C 255 $c.a)
        Put-Chip $g $c.t $c.a ($c.x + 9) 14 42 18 9.5 '#0A1220'
    }
    Put-Panel $g 6 201 308 35 10 ([Drawing.Color]::FromArgb(210, 8, 14, 26)) ([Drawing.Color]::FromArgb(232, 5, 9, 18)) ([Drawing.Color]::FromArgb(120, 200, 225, 255)) $null
    Put-Fill $g '#C8E1FF' 90 114 208 1 21; Put-Fill $g '#C8E1FF' 90 196 208 1 21
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#FFB347') 206 219 'L'
}
$rwEl = {
    Add-El 1 2 60 218 0 0 26 '#FFFFFF' '18:04' '18:04'
    Add-El 3 3 155 219 0 0 16 '#5CC8FF' '12/05' '12/05'
    foreach ($c in $rwCards) {
        Add-S ($c.x + 110) 23 $c.m 2 17 $c.a
        Add-S ($c.x + 75) 61 $c.m 1 33 '#FFFFFF'
    }
    Add-S 274 219 2 2 16 '#FFFFFF'
}
Build-Theme 'RainyWindow' $YH 134 $rwUi $rwEl $rwBg 0.12

# =====================================================================
# 36. DESERT DUNES (sunset, rolling dunes, cacti)
# =====================================================================
$rndD = New-Object Random(2303)
$ddSky = New-Layer
Put-VGrad $ddSky.g 0 $H @('#2B1250', '#8A2B6B', '#F0703A', '#FFD27A') ([single[]]@(0, 0.35, 0.68, 1))
$ddSky.g.Dispose()
$ddStars = 1..40 | ForEach-Object { @{ x = $rndD.Next(0, $W); y = $rndD.Next(0, 90); k = $rndD.Next(1, 4); p = $rndD.NextDouble() } }
$ddSand = 1..40 | ForEach-Object { @{ x0 = $rndD.NextDouble(); y = $rndD.Next(176, 238); k = $rndD.Next(1, 4); len = $rndD.Next(6, 18) } }
$ddBirds = 1..4 | ForEach-Object { @{ x0 = $rndD.NextDouble(); y = $rndD.Next(104, 136); p = $rndD.NextDouble(); s = 0.8 + $rndD.NextDouble() * 0.5 } }
function Put-Cactus($g, [double]$x, [double]$by, [double]$sc, $color) {
    Put-RR $g $color ($x - 3 * $sc) ($by - 30 * $sc) (6 * $sc) (32 * $sc) (3 * $sc)
    Put-RR $g $color ($x - 11 * $sc) ($by - 20 * $sc) (4 * $sc) (11 * $sc) (2 * $sc)
    Put-RR $g $color ($x - 11 * $sc) ($by - 12 * $sc) (10 * $sc) (4 * $sc) (2 * $sc)
    Put-RR $g $color ($x + 7 * $sc) ($by - 25 * $sc) (4 * $sc) (12 * $sc) (2 * $sc)
    Put-RR $g $color ($x + 1 * $sc) ($by - 16 * $sc) (10 * $sc) (4 * $sc) (2 * $sc)
}
$ddBg = {
    param($g, $t)
    $g.DrawImageUnscaled($ddSky.bmp, 0, 0)
    foreach ($s in $ddStars) { Put-Dot $g ([Drawing.Color]::FromArgb([int](90 + 80 * [Math]::Sin($TAU * ($s.k * $t + $s.p))), 255, 240, 220)) $s.x $s.y 1.6 1.6 }
    $pulse = 0.5 + 0.5 * [Math]::Sin($TAU * 2 * $t)
    Put-Blob $g 160 170 (130 + 8 * $pulse) (100 + 6 * $pulse) (Get-C 200 '#FFE9A0')
    Put-Dot $g (Get-C 255 '#FFF3C4') 122 132 76 76
    for ($i = 0; $i -lt 4; $i++) { Put-Fill $g '#F0703A' 120 118 (176 + $i * 9 + 2 * [Math]::Sin($TAU * (2 * $t + $i / 4.0))) 84 (2 + $i) }
    foreach ($b in $ddBirds) {
        $x = (Get-Frac ($b.x0 + $t)) * ($W + 40) - 20
        $dy = 3 * $b.s * [Math]::Sin($TAU * (6 * $t + $b.p))
        Put-Line $g (Get-C 255 '#2B1250') 1.4 ($x - 6 * $b.s) ($b.y - $dy) $x $b.y
        Put-Line $g (Get-C 255 '#2B1250') 1.4 $x $b.y ($x + 6 * $b.s) ($b.y - $dy)
    }
    Put-Ridge $g (Get-C 255 '#B5472E') 186 8 46 3 17 ($TAU * $t)
    Put-Cactus $g 34 196 0.8 (Get-C 255 '#5A1F2A')
    Put-Cactus $g 262 192 0.6 (Get-C 255 '#5A1F2A')
    Put-Ridge $g (Get-C 255 '#7A2A2C') 204 9 60 3 23 (1.3 - $TAU * $t)
    Put-Cactus $g 292 222 1.1 (Get-C 255 '#2A0E1E')
    Put-Ridge $g (Get-C 255 '#3D1424') 224 7 80 2 29 ($TAU * $t + 2.1)
    foreach ($s in $ddSand) {
        $x = (Get-Frac ($s.x0 + $s.k * $t)) * ($W + 60) - 30
        Put-Line $g ([Drawing.Color]::FromArgb(90, 255, 210, 150)) 1 $x $s.y ($x + $s.len) ($s.y - 1)
    }
}
$ddCards = @(@{ x = 6; t = 'CPU'; a = '#FFD27A'; m = 0 }, @{ x = 163; t = 'GPU'; a = '#FF8FB0'; m = 1 })
$ddUi = {
    param($g)
    $ft = [Drawing.Color]::FromArgb(150, 34, 10, 44); $fb = [Drawing.Color]::FromArgb(190, 22, 6, 30)
    Put-Panel $g 44 6 232 90 16 $ft $fb ([Drawing.Color]::FromArgb(110, 255, 230, 190)) $null
    foreach ($c in $ddCards) {
        Put-Panel $g $c.x 102 151 78 12 $ft $fb (Get-C 150 $c.a) (Get-C 255 $c.a)
        Put-Chip $g $c.t $c.a ($c.x + 8) 110 42 18 9.5 '#2B1250'
    }
    Put-Panel $g 6 210 308 27 8 ([Drawing.Color]::FromArgb(200, 30, 8, 36)) ([Drawing.Color]::FromArgb(225, 18, 4, 22)) ([Drawing.Color]::FromArgb(120, 255, 210, 122)) $null
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#FFD27A') 15 224 'L'
    Put-Text $g 'FAN' 'Segoe UI' 10 (Get-C 255 '#FF8FB0') 150 224 'L'
}
$ddEl = {
    Add-Clock 160 41 43 '#FFFFFF' 114 81 12 '#FFD27A' 216 81 13 '#FFFFFF'
    foreach ($c in $ddCards) {
        Add-S ($c.x + 110) 119 $c.m 2 16 $c.a
        Add-S ($c.x + 76) 154 $c.m 1 30 '#FFFFFF'
    }
    Add-S 82 224 2 2 15 '#FFFFFF'
    Add-S 244 224 5 1 14 '#FFFFFF'
}
Build-Theme 'DesertDunes' $YH 134 $ddUi $ddEl $ddBg 0.2

# =====================================================================
# 37. CIRCUIT BOARD (PCB traces with travelling signals)
# =====================================================================
$rndC = New-Object Random(2404)
$cbPaths = New-Object Collections.ArrayList
$cbDirs = @(@(1, 0), @(0, 1), @(-1, 0), @(0, -1), @(1, 1), @(1, -1), @(-1, 1), @(-1, -1))
for ($i = 0; $i -lt 30; $i++) {
    $px = $rndC.Next(0, 33) * 10; $py = $rndC.Next(0, 25) * 10
    $pts = New-Object 'Collections.Generic.List[Drawing.PointF]'
    $cum = New-Object 'Collections.Generic.List[double]'
    $pts.Add((New-P $px $py)); $cum.Add(0)
    $total = 0.0; $last = -1
    for ($sg = 0; $sg -lt $rndC.Next(3, 7); $sg++) {
        do { $di = $rndC.Next(0, 8) } while ($di -eq $last)
        $last = $di; $n = $rndC.Next(2, 9)
        $nx = [Math]::Max(-10, [Math]::Min(330, $px + $cbDirs[$di][0] * $n * 10)); $ny = [Math]::Max(-10, [Math]::Min(250, $py + $cbDirs[$di][1] * $n * 10))
        $seg = [Math]::Sqrt(($nx - $px) * ($nx - $px) + ($ny - $py) * ($ny - $py))
        if ($seg -lt 1) { continue }
        $total += $seg; $px = $nx; $py = $ny
        $pts.Add((New-P $px $py)); $cum.Add($total)
    }
    if ($pts.Count -lt 2) { continue }
    [void]$cbPaths.Add(@{ pts = $pts.ToArray(); cum = $cum.ToArray(); total = $total; k = $rndC.Next(1, 4); p = $rndC.NextDouble(); hex = @('#39FF88', '#FFD23F', '#5CE1FF')[$rndC.Next(0, 3)] })
}
$cbLayer = New-Layer
$cg = $cbLayer.g
Put-VGrad $cg 0 $H @('#03140C', '#062416', '#03140C') ([single[]]@(0, 0.5, 1))
for ($gx = 0; $gx -lt $W; $gx += 10) { for ($gy = 0; $gy -lt $H; $gy += 10) { Put-Fill $cg '#39FF88' 22 $gx $gy 1 1 } }
foreach ($cp in $cbPaths) {
    $pen = New-Object Drawing.Pen((Get-C 255 '#0E5A34'), 2.2); $pen.LineJoin = 'Round'
    $cg.DrawLines($pen, $cp.pts); $pen.Dispose()
    foreach ($e in @($cp.pts[0], $cp.pts[$cp.pts.Length - 1])) {
        Put-Dot $cg (Get-C 255 '#B8892B') ($e.X - 3.5) ($e.Y - 3.5) 7 7
        Put-Dot $cg (Get-C 255 '#03140C') ($e.X - 1.5) ($e.Y - 1.5) 3 3
    }
}
foreach ($chip in @(@(24, 96, 34, 22), @(250, 150, 40, 26))) {
    Put-RR $cg (Get-C 255 '#0A0F0C') $chip[0] $chip[1] $chip[2] $chip[3] 2
    for ($pin = $chip[0] + 3; $pin -lt $chip[0] + $chip[2] - 2; $pin += 5) { Put-Fill $cg '#B8B8B8' 255 $pin ($chip[1] - 3) 2 3; Put-Fill $cg '#B8B8B8' 255 $pin ($chip[1] + $chip[3]) 2 3 }
}
$cg.Dispose()
$cbBg = {
    param($g, $t)
    $g.DrawImageUnscaled($cbLayer.bmp, 0, 0)
    foreach ($cp in $cbPaths) {
        for ($j = 6; $j -ge 0; $j--) {
            $d = ((Get-Frac ($cp.k * $t + $cp.p)) * ($cp.total + 60)) - $j * 5
            if ($d -lt 0 -or $d -gt $cp.total) { continue }
            $si = 1
            while ($si -lt $cp.cum.Length - 1 -and $cp.cum[$si] -lt $d) { $si++ }
            $f = ($d - $cp.cum[$si - 1]) / [Math]::Max(0.001, ($cp.cum[$si] - $cp.cum[$si - 1]))
            $x = $cp.pts[$si - 1].X + ($cp.pts[$si].X - $cp.pts[$si - 1].X) * $f
            $y = $cp.pts[$si - 1].Y + ($cp.pts[$si].Y - $cp.pts[$si - 1].Y) * $f
            if ($j -eq 0) { Put-Blob $g $x $y 9 9 (Get-C 230 $cp.hex); Put-Dot $g ([Drawing.Color]::FromArgb(255, 255, 255, 255)) ($x - 1.5) ($y - 1.5) 3 3 }
            else { Put-Dot $g (Get-C ([int](200 * (1 - $j / 7.0))) $cp.hex) ($x - 1.3) ($y - 1.3) 2.6 2.6 }
        }
    }
}
$cbRows = @(@{ y = 50; t = 'CPU'; a = '#39FF88'; m = 0 }, @{ y = 124; t = 'GPU'; a = '#FFD23F'; m = 1 })
$cbUi = {
    param($g)
    foreach ($r in $cbRows) {
        Put-Panel $g 6 $r.y 308 68 6 ([Drawing.Color]::FromArgb(195, 2, 14, 8)) ([Drawing.Color]::FromArgb(225, 1, 8, 4)) (Get-C 200 $r.a) (Get-C 255 $r.a)
        for ($pin = 0; $pin -lt 5; $pin++) { Put-Fill $g $r.a 220 3 ($r.y + 10 + $pin * 11) 3 5; Put-Fill $g $r.a 220 314 ($r.y + 10 + $pin * 11) 3 5 }
        Put-Text $g $r.t 'Consolas' 17 (Get-C 255 $r.a) 16 ($r.y + 35) 'L'
    }
    Put-Panel $g 6 200 308 35 6 ([Drawing.Color]::FromArgb(205, 2, 14, 8)) ([Drawing.Color]::FromArgb(230, 1, 8, 4)) (Get-C 160 '#39FF88') $null
    Put-Text $g 'RAM' 'Consolas' 11 (Get-C 255 '#39FF88') 16 218 'L'
    Put-Text $g 'FAN' 'Consolas' 11 (Get-C 255 '#FFD23F') 148 218 'L'
}
$cbEl = {
    Add-Clock 66 24 26 '#FFFFFF' 178 25 11 '#39FF88' 272 24 15 '#FFD23F'
    foreach ($r in $cbRows) {
        Add-S 152 ($r.y + 34) $r.m 1 34 '#FFFFFF'
        Add-S 264 ($r.y + 35) $r.m 2 21 $r.a
    }
    Add-S 84 218 2 2 16 '#FFFFFF'
    Add-S 244 218 5 1 15 '#FFFFFF'
}
Build-Theme 'CircuitBoard' $YH 134 $cbUi $cbEl $cbBg 0.3

# =====================================================================
# 38. LANTERN FESTIVAL (paper lanterns rising over a lake)
# =====================================================================
$rndL = New-Object Random(2505)
$lfSky = New-Layer
Put-VGrad $lfSky.g 0 $H @('#070B24', '#16204E', '#3A2A5E', '#0A0E26') ([single[]]@(0, 0.5, 0.78, 1))
foreach ($i in 1..70) { Put-Dot $lfSky.g ([Drawing.Color]::FromArgb($rndL.Next(60, 200), 255, 255, 255)) $rndL.Next(0, $W) $rndL.Next(0, 170) 1.4 1.4 }
Put-Ridge $lfSky.g (Get-C 255 '#0B1030') 176 10 52 4 19 0.6
Put-Ridge $lfSky.g (Get-C 255 '#060920') 188 6 70 3 25 2.2
Put-Fill $lfSky.g '#0A1034' 255 0 196 $W 44
$lfSky.g.Dispose()
$lfLanterns = 1..24 | ForEach-Object { @{ x = $rndL.Next(8, $W - 8); k = $rndL.Next(1, 3); p = $rndL.NextDouble(); s = 0.55 + $rndL.NextDouble() * 0.9; sk = $rndL.Next(1, 4) } }
$lfBg = {
    param($g, $t)
    $g.DrawImageUnscaled($lfSky.bmp, 0, 0)
    foreach ($l in ($lfLanterns | Sort-Object { $_.s })) {
        $u = Get-Frac ($l.k * $t + $l.p)
        $y = 206 - $u * 240
        $x = $l.x + 7 * $l.s * [Math]::Sin($TAU * ($l.sk * $t + $l.p))
        $s = $l.s; $fl = 0.8 + 0.2 * [Math]::Sin($TAU * (6 * $t + $l.p))
        # reflection on the water
        if ($u -lt 0.45) { Put-Blob $g $x (212 + 30 * $u) (7 * $s) (10 * $s) ([Drawing.Color]::FromArgb([int](150 * (1 - $u / 0.45)), 255, 170, 70)) }
        Put-Blob $g $x $y (20 * $s) (22 * $s) ([Drawing.Color]::FromArgb([int](150 * $fl), 255, 150, 50))
        Put-Poly $g (Get-C 255 '#FF9A3C') @(($x - 6 * $s), ($y - 9 * $s), ($x + 6 * $s), ($y - 9 * $s), ($x + 4.5 * $s), ($y + 8 * $s), ($x - 4.5 * $s), ($y + 8 * $s))
        Put-Blob $g $x ($y + 3 * $s) (6 * $s) (9 * $s) ([Drawing.Color]::FromArgb([int](255 * $fl), 255, 244, 190))
        Put-Fill $g '#7A3410' 255 ($x - 4.5 * $s) ($y + 8 * $s) (9 * $s) (1.5 * $s)
    }
    for ($i = 0; $i -lt 5; $i++) { Put-Fill $g '#FFC27A' 26 0 (202 + $i * 8 + 1.5 * [Math]::Sin($TAU * (2 * $t + $i / 5.0))) $W 1 }
}
$lfCards = @(@{ x = 6; t = 'CPU'; a = '#FFB347'; m = 0 }, @{ x = 163; t = 'GPU'; a = '#FF7FA8'; m = 1 })
$lfUi = {
    param($g)
    $ft = [Drawing.Color]::FromArgb(150, 8, 10, 34); $fb = [Drawing.Color]::FromArgb(195, 5, 6, 22)
    foreach ($c in $lfCards) {
        Put-Panel $g $c.x 6 151 84 14 $ft $fb (Get-C 150 $c.a) (Get-C 255 $c.a)
        Put-Chip $g $c.t $c.a ($c.x + 9) 14 42 18 9.5 '#0A0E26'
    }
    Put-Panel $g 6 201 308 35 10 ([Drawing.Color]::FromArgb(205, 8, 10, 34)) ([Drawing.Color]::FromArgb(230, 5, 6, 22)) (Get-C 150 '#FFB347') $null
    Put-Fill $g '#FFB347' 110 114 208 1 21; Put-Fill $g '#FFB347' 110 196 208 1 21
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#FFB347') 206 219 'L'
}
$lfEl = {
    Add-El 1 2 60 218 0 0 26 '#FFFFFF' '18:04' '18:04'
    Add-El 3 3 155 219 0 0 16 '#FFB347' '12/05' '12/05'
    foreach ($c in $lfCards) {
        Add-S ($c.x + 110) 23 $c.m 2 17 $c.a
        Add-S ($c.x + 75) 61 $c.m 1 33 '#FFFFFF'
    }
    Add-S 274 219 2 2 16 '#FFFFFF'
}
Build-Theme 'LanternFestival' $YH 134 $lfUi $lfEl $lfBg 0.12
