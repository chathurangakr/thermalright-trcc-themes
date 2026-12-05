param(
    [string]$OutDir,
    [int]$Frames = 240,
    [string]$Only = '',
    [string]$Lib3 = (Join-Path $PSScriptRoot 'makethemes3.ps1'),
    [string]$Lib2 = (Join-Path $PSScriptRoot 'makethemes2.ps1')
)
# Big-text themes. Loads the shared helpers from the earlier scripts without rebuilding their themes.
$myOnly4 = $Only
. $Lib3 -OutDir $OutDir -Frames $Frames -Only '__none__' -Lib $Lib2
$Only = $myOnly4

function Get-Lerp([string]$a, [string]$b, [double]$f, [int]$al = 255) {
    $ca = [Drawing.ColorTranslator]::FromHtml($a); $cb = [Drawing.ColorTranslator]::FromHtml($b)
    $f = [Math]::Max(0.0, [Math]::Min(1.0, $f))
    [Drawing.Color]::FromArgb($al, [int]($ca.R + ($cb.R - $ca.R) * $f), [int]($ca.G + ($cb.G - $ca.G) * $f), [int]($ca.B + ($cb.B - $ca.B) * $f))
}
function Put-Chip($g, [string]$text, [string]$hex, [single]$x, [single]$y, [single]$wd, [single]$ht, [single]$pt, [string]$ink) {
    $chip = New-RR $x $y $wd $ht ($ht / 2 - 0.5)
    $cbr = New-Object Drawing.SolidBrush((Get-C 240 $hex)); $g.FillPath($cbr, $chip); $cbr.Dispose(); $chip.Dispose()
    Put-Text $g $text 'Segoe UI' $pt (Get-C 255 $ink) ($x + $wd / 2) ($y + $ht / 2)
}

# =====================================================================
# 9. ORBIT (two planets, orbiting moons)
# =====================================================================
$rndO2 = New-Object Random(101)
$orStars = 1..80 | ForEach-Object { @{ x = $rndO2.Next(0, $W); y = $rndO2.Next(0, $H); s = 0.8 + $rndO2.NextDouble() * 1.4; k = $rndO2.Next(1, 4); p = $rndO2.NextDouble() } }
$orPlanets = @(
    @{ cx = 84;  cy = 132; r = 62; c1 = '#5AB8FF'; c2 = '#0A2670'; band = '#062058'; t = 'CPU'; m = 0 },
    @{ cx = 236; cy = 132; r = 62; c1 = '#FF9A5A'; c2 = '#6E1024'; band = '#5A0C1C'; t = 'GPU'; m = 1 }
)
$orLayer = New-Layer
foreach ($pl in $orPlanets) {
    $og = $orLayer.g
    Put-Blob $og $pl.cx $pl.cy 84 84 (Get-C 120 $pl.c1)
    $path = New-Object Drawing.Drawing2D.GraphicsPath
    $path.AddEllipse(($pl.cx - $pl.r), ($pl.cy - $pl.r), (2 * $pl.r), (2 * $pl.r))
    $pg = New-Object Drawing.Drawing2D.PathGradientBrush($path)
    $pg.CenterPoint = New-P ($pl.cx - 22) ($pl.cy - 26)
    $pg.CenterColor = Get-C 255 $pl.c1
    $pg.SurroundColors = @((Get-C 255 $pl.c2))
    $og.FillPath($pg, $path); $pg.Dispose()
    $og.SetClip($path)
    foreach ($bd in @(@(-34, 9), @(-8, 6), @(22, 12), @(44, 7))) { Put-Dot $og (Get-C 70 $pl.band) ($pl.cx - 90) ($pl.cy + $bd[0]) 180 $bd[1] }
    Put-Dot $og ([Drawing.Color]::FromArgb(95, 0, 0, 10)) ($pl.cx - 54) ($pl.cy - 54) 108 108
    $og.ResetClip(); $path.Dispose()
}
$orLayer.g.Dispose()
$orMoons = @(
    @{ pi = 0; k = 1; p = 0.10; s = 9; hex = '#E8F4FF' }, @{ pi = 0; k = 2; p = 0.55; s = 6; hex = '#A8FFE0' },
    @{ pi = 1; k = 1; p = 0.60; s = 10; hex = '#FFE9C4' }, @{ pi = 1; k = 2; p = 0.20; s = 6; hex = '#FFB7D5' }
)
function Put-Moons($g, [double]$t, [bool]$front) {
    foreach ($mn in $orMoons) {
        $pl = $orPlanets[$mn.pi]
        $ang = $TAU * ($mn.k * $t + $mn.p)
        if (([Math]::Sin($ang) -ge 0) -ne $front) { continue }
        $mx = $pl.cx + 76 * [Math]::Cos($ang)
        $my = $pl.cy + 40 + 16 * [Math]::Sin($ang) + 0.12 * ($mx - $pl.cx)
        Put-Dot $g (Get-C 60 $mn.hex) ($mx - $mn.s) ($my - $mn.s) (2 * $mn.s) (2 * $mn.s)
        Put-Dot $g (Get-C 255 $mn.hex) ($mx - $mn.s / 2) ($my - $mn.s / 2) $mn.s $mn.s
    }
}
$orBg = {
    param($g, $t)
    $base = New-Object Drawing.Drawing2D.LinearGradientBrush((New-P 0 -1), (New-P $W ($H + 1)), (Get-C 255 '#04030E'), (Get-C 255 '#0C1236'))
    $g.FillRectangle($base, 0, 0, $W, $H); $base.Dispose()
    Put-Blob $g (160 + 90 * [Math]::Cos($TAU * $t)) (60 + 30 * [Math]::Sin($TAU * $t)) 170 110 (Get-C 70 '#7A2BFF')
    Put-Blob $g (160 - 100 * [Math]::Cos($TAU * $t)) (200 - 30 * [Math]::Sin($TAU * 2 * $t)) 170 100 (Get-C 60 '#00B7FF')
    foreach ($s in $orStars) {
        $al = [int](60 + 190 * (0.5 + 0.5 * [Math]::Sin($TAU * ($s.k * $t + $s.p))))
        Put-Dot $g ([Drawing.Color]::FromArgb($al, 255, 255, 255)) $s.x $s.y $s.s $s.s
    }
    if ($t -gt 0.55 -and $t -lt 0.63) {
        $u = ($t - 0.55) / 0.08
        $pen = New-Object Drawing.Pen([Drawing.Color]::FromArgb([int](230 * [Math]::Sin([Math]::PI * $u)), 255, 255, 255), 1.6)
        $sx = 30 + 240 * $u; $sy = 46 + 16 * $u
        $g.DrawLine($pen, [single]($sx - 26), [single]($sy - 2), [single]$sx, [single]$sy); $pen.Dispose()
    }
    Put-Moons $g $t $false
    $g.DrawImageUnscaled($orLayer.bmp, 0, 0)
    Put-Moons $g $t $true
}
$orUi = {
    param($g)
    foreach ($pl in $orPlanets) { Put-Text $g $pl.t 'Segoe UI' 11 ([Drawing.Color]::FromArgb(235, 255, 255, 255)) $pl.cx 94 }
    Put-Panel $g 6 203 308 32 9 ([Drawing.Color]::FromArgb(140, 8, 10, 34)) ([Drawing.Color]::FromArgb(175, 4, 5, 20)) ([Drawing.Color]::FromArgb(90, 255, 255, 255)) $null
    $i = 0
    foreach ($lb in @(@('RAM', '#B9C8FF'), @('CPU', '#7FD0FF'), @('GPU', '#FFB58A'))) { Put-Text $g $lb[0] 'Segoe UI' 9.5 (Get-C 255 $lb[1]) (14 + 104 * $i) 219.5 'L'; $i++ }
}
$orEl = {
    Add-Clock 160 26 27 '#FFFFFF' 50 27 11 '#B9C8FF' 274 27 14 '#FFFFFF'
    foreach ($pl in $orPlanets) {
        Add-S $pl.cx 128 $pl.m 1 31 '#FFFFFF'
        Add-S $pl.cx 166 $pl.m 2 18 '#FFFFFF'
    }
    Add-S 76 219 2 2 14 '#FFFFFF'; Add-S 180 219 0 4 14 '#FFFFFF'; Add-S 282 219 1 4 14 '#FFFFFF'
}
Build-Theme 'OrbitPlanets' $YH 134 $orUi $orEl $orBg 0.18

# =====================================================================
# 10. AQUARIUM (fish, bubbles, seaweed)
# =====================================================================
$rndA = New-Object Random(55)
$aqFish = @(
    @{ x0 = 0.10; y = 22;  k = 1;  len = 26; body = '#FF9A3C'; fin = '#FFD166' },
    @{ x0 = 0.55; y = 121; k = -1; len = 20; body = '#FF6FA5'; fin = '#FFC2DA' },
    @{ x0 = 0.80; y = 200; k = 2;  len = 16; body = '#FFE066'; fin = '#FFF3B0' },
    @{ x0 = 0.35; y = 214; k = -1; len = 30; body = '#4FD8C4'; fin = '#B5FFF2' },
    @{ x0 = 0.65; y = 42;  k = -2; len = 14; body = '#C9A0FF'; fin = '#EAD9FF' }
)
$aqWeed = 1..9 | ForEach-Object { @{ x = $rndA.Next(4, 316); ht = $rndA.Next(34, 80); p = $rndA.NextDouble(); k = $rndA.Next(1, 3); hex = @('#1FA36B', '#2CC98A', '#17805A')[$rndA.Next(0, 3)] } }
$aqBub = 1..24 | ForEach-Object { @{ x = $rndA.Next(4, 316); p = $rndA.NextDouble(); k = $rndA.Next(1, 3); s = 3 + $rndA.NextDouble() * 6; k2 = $rndA.Next(1, 4); p2 = $rndA.NextDouble() } }
function Put-Fish($g, [double]$x, [double]$y, [double]$len, [int]$dir, [string]$body, [string]$fin, [double]$wag) {
    Put-Poly $g (Get-C 255 $fin) @(($x - $dir * $len * 0.38), $y, ($x - $dir * $len * 0.85), ($y - $len * 0.3 + $wag), ($x - $dir * $len * 0.85), ($y + $len * 0.3 + $wag))
    Put-Poly $g (Get-C 255 $fin) @(($x - $dir * $len * 0.1), ($y - $len * 0.2), ($x - $dir * $len * 0.3), ($y - $len * 0.42), ($x + $dir * $len * 0.12), ($y - $len * 0.2))
    Put-Dot $g (Get-C 255 $body) ($x - $len * 0.5) ($y - $len * 0.25) $len ($len * 0.5)
    Put-Dot $g $white ($x + $dir * $len * 0.26 - 2) ($y - $len * 0.1 - 2) 4.4 4.4
    Put-Dot $g ([Drawing.Color]::FromArgb(255, 10, 20, 40)) ($x + $dir * $len * 0.29 - 1) ($y - $len * 0.1 - 1) 2.2 2.2
}
$aqBg = {
    param($g, $t)
    Put-VGrad $g 0 $H @('#2C9BD8', '#0E5FA8', '#052E66', '#021634') ([single[]]@(0, 0.25, 0.65, 1))
    for ($i = 0; $i -lt 4; $i++) {
        $rx = 40 + 80 * $i + 14 * [Math]::Sin($TAU * ($t + $i * 0.25))
        $al = [int](20 + 12 * [Math]::Sin($TAU * (2 * $t + $i * 0.3)))
        Put-Poly $g ([Drawing.Color]::FromArgb($al, 210, 245, 255)) @($rx, 0, ($rx + 34), 0, ($rx - 50), $H, ($rx - 110), $H)
    }
    foreach ($wd in $aqWeed) {
        $pts = New-Object 'Collections.Generic.List[Drawing.PointF]'
        for ($i = 0; $i -le 8; $i++) {
            $f = $i / 8.0
            $pts.Add((New-P ($wd.x + 9 * [Math]::Pow($f, 1.4) * [Math]::Sin($TAU * ($wd.k * $t + $wd.p) + $i * 0.6)) (236 - $wd.ht * $f)))
        }
        $pen = New-Object Drawing.Pen((Get-C 255 $wd.hex), 4); $pen.StartCap = 'Round'; $pen.EndCap = 'Round'; $pen.LineJoin = 'Round'
        $g.DrawLines($pen, $pts.ToArray()); $pen.Dispose()
    }
    Put-Ridge $g (Get-C 255 '#C2A468') 230 3 26 2 9 0.4
    foreach ($f in $aqFish) {
        $dir = [Math]::Sign($f.k)
        $x = (Get-Frac ($f.x0 + $f.k * $t)) * ($W + 80) - 40
        $y = $f.y + 4 * [Math]::Sin($TAU * (2 * $t + $f.x0))
        Put-Fish $g $x $y $f.len $dir $f.body $f.fin (2.5 * [Math]::Sin($TAU * (12 * $t + $f.x0)))
    }
    foreach ($b in $aqBub) {
        $pr = Get-Frac ($b.k * $t + $b.p)
        $y = $H + 10 - $pr * ($H + 20)
        $x = $b.x + 5 * [Math]::Sin($TAU * ($b.k2 * $t + $b.p2))
        $pen = New-Object Drawing.Pen([Drawing.Color]::FromArgb(170, 220, 245, 255), 1)
        $g.DrawEllipse($pen, [single]$x, [single]$y, [single]$b.s, [single]$b.s); $pen.Dispose()
        Put-Dot $g ([Drawing.Color]::FromArgb(40, 220, 245, 255)) $x $y $b.s $b.s
    }
}
$aqRows = @(@{ y = 46; t = 'CPU'; a = '#8FE3FF'; m = 0 }, @{ y = 124; t = 'GPU'; a = '#FFC98A'; m = 1 })
$aqUi = {
    param($g)
    $ft = [Drawing.Color]::FromArgb(115, 2, 24, 60); $fb = [Drawing.Color]::FromArgb(160, 1, 14, 40)
    Put-Panel $g 6 4 308 36 10 $ft $fb ([Drawing.Color]::FromArgb(110, 255, 255, 255)) $null
    foreach ($r in $aqRows) {
        Put-Panel $g 6 $r.y 308 72 14 $ft $fb (Get-C 140 $r.a) (Get-C 255 $r.a)
        Put-Text $g $r.t 'Segoe UI' 15 (Get-C 255 $r.a) 16 ($r.y + 37) 'L'
    }
    Put-Panel $g 6 202 308 34 10 $ft $fb ([Drawing.Color]::FromArgb(110, 255, 255, 255)) $null
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#8FE3FF') 15 219.5 'L'
    Put-Text $g 'FAN' 'Segoe UI' 10 (Get-C 255 '#FFC98A') 150 219.5 'L'
}
$aqEl = {
    Add-Clock 62 22 23 '#FFFFFF' 176 23 11 '#BFEFFF' 270 22 15 '#FFFFFF'
    foreach ($r in $aqRows) {
        Add-S 148 ($r.y + 36) $r.m 1 34 '#FFFFFF'
        Add-S 266 ($r.y + 37) $r.m 2 21 $r.a
    }
    Add-S 82 219 2 2 16 '#FFFFFF'
    Add-S 244 219 5 1 15 '#FFFFFF'
}
Build-Theme 'Aquarium' $YH 134 $aqUi $aqEl $aqBg 0.3

# =====================================================================
# 11. PIXEL QUEST (8-bit side scroller)
# =====================================================================
$pxSky = '#140F3D', '#221560', '#3A1C7A', '#5A2590', '#8A3A9C', '#C45A9A', '#F08A8A', '#FFC27A'
$pxFar = 0..79 | ForEach-Object { [int][Math]::Round(13 + 7 * [Math]::Sin($TAU * $_ / 80 * 2) + 4 * [Math]::Sin($TAU * $_ / 80 * 5 + 1)) }
$pxNear = 0..79 | ForEach-Object { [int][Math]::Round(6 + 4 * [Math]::Sin($TAU * $_ / 80 * 3 + 1) + 2 * [Math]::Sin($TAU * $_ / 80 * 7)) }
$rndX = New-Object Random(3)
$pxStars = 1..26 | ForEach-Object { @{ x = 4 * $rndX.Next(0, 80); y = 4 * $rndX.Next(0, 26); k = $rndX.Next(1, 5); p = $rndX.NextDouble() } }
$pxHero = @(
    '..kkkkkk..',
    '.kbbbbbbk.',
    '.kbwkbwkk.',
    '.kbbbbbbk.',
    '..kkkkkk..',
    '.kyyyyyyk.',
    'kbkyyyykbk',
    'kbkyyyykbk',
    '.kkyyyykk.',
    '..kb..bk..',
    '..kk..kk..'
)
$pxHeart = @('.rr.rr.', 'rrrrrrr', 'rrrrrrr', '.rrrrr.', '..rrr..', '...r...')
$pxPal = @{ k = '#1B1B2F'; b = '#4FC3F7'; w = '#FFFFFF'; y = '#FFD54F'; r = '#FF4D6D' }
function Put-Sprite($g, [string[]]$rows, [int]$x, [int]$y, [int]$sc) {
    for ($ry = 0; $ry -lt $rows.Length; $ry++) {
        $row = $rows[$ry]
        for ($rx = 0; $rx -lt $row.Length; $rx++) {
            $ch = [string]$row[$rx]
            if ($ch -ne '.') { Put-Fill $g $pxPal[$ch] 255 ($x + $rx * $sc) ($y + $ry * $sc) $sc $sc }
        }
    }
}
$pxBg = {
    param($g, $t)
    $g.SmoothingMode = 'None'; $g.PixelOffsetMode = 'None'
    for ($i = 0; $i -lt 8; $i++) { Put-Fill $g $pxSky[$i] 255 0 ($i * 26) $W 26 }
    foreach ($s in $pxStars) { if ([Math]::Sin($TAU * ($s.k * $t + $s.p)) -gt -0.3) { Put-Fill $g '#FFFFFF' 255 $s.x $s.y 4 4 } }
    $sf1 = [int][Math]::Floor($t * 80); $sf2 = [int][Math]::Floor($t * 160)
    for ($c = 0; $c -lt 80; $c++) {
        $hh = $pxFar[($c + $sf1) % 80] * 4
        Put-Fill $g '#5B4BB7' 255 ($c * 4) (208 - $hh) 4 $hh
    }
    for ($c = 0; $c -lt 80; $c++) {
        $hh = $pxNear[($c + $sf2) % 80] * 4
        Put-Fill $g '#2E2270' 255 ($c * 4) (208 - $hh) 4 $hh
    }
    $gs = ([int][Math]::Floor($t * 240)) * 4
    Put-Fill $g '#5BD66B' 255 0 208 $W 8
    Put-Fill $g '#7A4A2B' 255 0 216 $W 24
    for ($i = 0; $i -lt 20; $i++) {
        $bx = ((($i * 16 - $gs) % 320) + 320) % 320
        Put-Fill $g '#3FA34D' 255 $bx 208 4 4
        Put-Fill $g '#5A3520' 255 $bx (220 + ($i % 2) * 8) 8 4
    }
    for ($i = 0; $i -lt 4; $i++) {
        $cxp = ((($i * 80 + 60 - $gs) % 320) + 320) % 320
        $cw = 4 * [int][Math]::Round(1 + 1.4 * [Math]::Abs([Math]::Cos($TAU * (4 * $t) + $i)))
        Put-Fill $g '#B8860B' 255 ($cxp - $cw / 2 - 0) 180 $cw 16
        Put-Fill $g '#FFD54F' 255 ($cxp - $cw / 2) 184 $cw 8
    }
    $hop = 4 * [int][Math]::Round(5 * [Math]::Abs([Math]::Sin($TAU * 4 * $t)))
    Put-Sprite $g $pxHero 12 (208 - 44 - $hop) 4
}
$pxUi = {
    param($g)
    $g.SmoothingMode = 'None'; $g.PixelOffsetMode = 'None'
    Put-Fill $g '#0A0820' 175 0 0 $W 40
    Put-Fill $g '#FFFFFF' 255 0 40 $W 2
    for ($i = 0; $i -lt 3; $i++) { Put-Sprite $g $pxHeart (124 + 26 * $i) 11 3 }
    foreach ($bx in 8, 164) {
        Put-Fill $g '#0A0820' 215 ($bx + 4) 50 140 86
        Put-Fill $g '#FFFFFF' 255 ($bx + 4) 46 140 4; Put-Fill $g '#FFFFFF' 255 ($bx + 4) 136 140 4
        Put-Fill $g '#FFFFFF' 255 $bx 50 4 86; Put-Fill $g '#FFFFFF' 255 ($bx + 144) 50 4 86
    }
    Put-Text $g 'CPU' 'Consolas' 13 (Get-C 255 '#FFD54F') 82 59
    Put-Text $g 'GPU' 'Consolas' 13 (Get-C 255 '#FF8FB0') 238 59
    Put-Fill $g '#0A0820' 190 88 146 228 26
    Put-Text $g 'RAM' 'Consolas' 11 (Get-C 255 '#4FC3F7') 93 159.5 'L'
    Put-Text $g 'FAN' 'Consolas' 11 (Get-C 255 '#5BD66B') 196 159.5 'L'
}
$pxEl = {
    Add-El 1 2 62 20 0 0 23 '#FFFFFF' '18:04' '18:04'
    Add-El 3 3 264 20 0 0 16 '#FFD54F' '12/05' '12/05'
    Add-S 82 96 0 1 29 '#FFFFFF';  Add-S 82 125 0 2 15 '#FFD54F'
    Add-S 238 96 1 1 29 '#FFFFFF'; Add-S 238 125 1 2 15 '#FF8FB0'
    Add-S 152 159 2 2 16 '#FFFFFF'
    Add-S 270 159 5 1 12 '#FFFFFF'
}
Build-Theme 'PixelQuest' 'Consolas' 0 $pxUi $pxEl $pxBg 0.11

# =====================================================================
# 12. DAY & NIGHT (a full day passes every loop)
# =====================================================================
$dnKeys = @(
    @(0.00, '#050B24', '#0E1B40'), @(0.20, '#2B2A66', '#F08A5D'), @(0.34, '#2472C8', '#69AEE8'),
    @(0.66, '#2472C8', '#69AEE8'), @(0.80, '#3A1F5C', '#F26B4E'), @(1.00, '#050B24', '#0E1B40')
)
$rndD = New-Object Random(64)
$dnStars = 1..60 | ForEach-Object { @{ x = $rndD.Next(0, $W); y = $rndD.Next(0, 180); s = 0.9 + $rndD.NextDouble() * 1.3; k = $rndD.Next(2, 7); p = $rndD.NextDouble() } }
$dnClouds = @(@{ x0 = 0.1; y = 30; sc = 1.0 }, @{ x0 = 0.5; y = 118; sc = 0.8 }, @{ x0 = 0.8; y = 66; sc = 1.2 })
$dnBg = {
    param($g, $t)
    $ki = 0; while ($ki -lt 4 -and $t -ge $dnKeys[$ki + 1][0]) { $ki++ }
    $ka = $dnKeys[$ki]; $kb = $dnKeys[$ki + 1]; $kf = ($t - $ka[0]) / ($kb[0] - $ka[0])
    $sky = New-Object Drawing.Drawing2D.LinearGradientBrush((New-P 0 -1), (New-P 0 211), (Get-Lerp $ka[1] $kb[1] $kf), (Get-Lerp $ka[2] $kb[2] $kf))
    $g.FillRectangle($sky, 0, 0, $W, 210); $sky.Dispose()
    $night = [Math]::Max(0.0, [Math]::Min(1.0, ([Math]::Abs($t - 0.5) - 0.28) / 0.1))
    $day = 1 - $night
    if ($night -gt 0) {
        foreach ($s in $dnStars) {
            $al = [int]($night * (70 + 180 * (0.5 + 0.5 * [Math]::Sin($TAU * ($s.k * $t + $s.p)))))
            Put-Dot $g ([Drawing.Color]::FromArgb($al, 255, 255, 255)) $s.x $s.y $s.s $s.s
        }
    }
    if ($t -gt 0.18 -and $t -lt 0.82) {
        $u = ($t - 0.2) / 0.6; $sx = 16 + 288 * $u; $sy = 218 - 196 * [Math]::Sin([Math]::PI * $u)
        Put-Blob $g $sx $sy 48 48 (Get-C 190 '#FFE08A')
        Put-Dot $g (Get-C 255 '#FFF4BF') ($sx - 14) ($sy - 14) 28 28
    }
    $mu = (Get-Frac ($t - 0.8)) / 0.4
    if ($mu -lt 1) {
        $mx = 16 + 288 * $mu; $my = 218 - 196 * [Math]::Sin([Math]::PI * $mu)
        Put-Blob $g $mx $my 40 40 (Get-C 120 '#BFD8FF')
        Put-Dot $g (Get-C 255 '#EEF4FF') ($mx - 12) ($my - 12) 24 24
        Put-Dot $g (Get-C 255 '#C9D6EE') ($mx - 5) ($my - 6) 6 6; Put-Dot $g (Get-C 255 '#C9D6EE') ($mx + 2) ($my + 3) 4 4
    }
    if ($day -gt 0) {
        foreach ($cl in $dnClouds) {
            $cx2 = (Get-Frac ($cl.x0 + $t)) * ($W + 120) - 60
            $cc = [Drawing.Color]::FromArgb([int](215 * $day), 255, 255, 255)
            Put-Dot $g $cc ($cx2 - 26 * $cl.sc) ($cl.y) (30 * $cl.sc) (16 * $cl.sc)
            Put-Dot $g $cc ($cx2 - 10 * $cl.sc) ($cl.y - 8 * $cl.sc) (30 * $cl.sc) (24 * $cl.sc)
            Put-Dot $g $cc ($cx2 + 6 * $cl.sc) ($cl.y) (30 * $cl.sc) (16 * $cl.sc)
        }
    }
    Put-Ridge $g (Get-Lerp '#0C2030' '#3E9B5A' $day) 200 7 44 3 15 0.8
    # cottage and tree
    Put-Fill $g '#000000' 0 0 0 1 1
    $hb = New-Object Drawing.SolidBrush((Get-Lerp '#161A2A' '#D98A5C' $day)); $g.FillRectangle($hb, 262, 190, 30, 20); $hb.Dispose()
    Put-Poly $g (Get-Lerp '#0A0C16' '#8A342E' $day) @(257, 191, 277, 176, 297, 191)
    Put-Poly $g (Get-Lerp '#2A1E18' '#5A4030' $day) @(273, 199, 281, 199, 281, 210, 273, 210)
    Put-Poly $g (Get-Lerp '#4A3A18' '#9FD8FF' $day) @(284, 195, 290, 195, 290, 201, 284, 201)
    if ($night -gt 0) {
        Put-Blob $g 287 198 14 14 ([Drawing.Color]::FromArgb([int](200 * $night), 255, 210, 90))
        Put-Poly $g ([Drawing.Color]::FromArgb([int](255 * $night), 255, 214, 102)) @(284, 195, 290, 195, 290, 201, 284, 201)
    }
    $tb = New-Object Drawing.SolidBrush((Get-Lerp '#0A0C10' '#5A3A22' $day)); $g.FillRectangle($tb, 148, 192, 4, 18); $tb.Dispose()
    $leaf = Get-Lerp '#05141A' '#237A40' $day
    Put-Dot $g $leaf 137 178 18 18; Put-Dot $g $leaf 146 172 18 20; Put-Dot $g $leaf 152 180 16 16
    Put-Ridge $g (Get-Lerp '#061520' '#2C7A44' $day) 212 4 30 2 11 2.1
}
$dnCards = @(@{ x = 6; t = 'CPU'; a = '#8FE3FF'; m = 0 }, @{ x = 163; t = 'GPU'; a = '#FFC98A'; m = 1 })
$dnUi = {
    param($g)
    $ft = [Drawing.Color]::FromArgb(105, 4, 10, 30); $fb = [Drawing.Color]::FromArgb(140, 2, 6, 20)
    Put-Panel $g 44 6 232 92 16 $ft $fb ([Drawing.Color]::FromArgb(80, 255, 255, 255)) $null
    foreach ($c in $dnCards) {
        Put-Panel $g $c.x 104 151 78 12 $ft $fb (Get-C 130 $c.a) (Get-C 255 $c.a)
        Put-Chip $g $c.t $c.a ($c.x + 8) 112 42 18 9.5 '#04101E'
    }
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#D8F7C2') 12 226 'L'
    Put-Text $g 'FAN' 'Segoe UI' 10 (Get-C 255 '#D8F7C2') 166 226 'L'
}
$dnEl = {
    Add-Clock 160 42 44 '#FFFFFF' 114 83 12 '#CFE8FF' 216 83 13 '#FFFFFF'
    foreach ($c in $dnCards) {
        Add-S ($c.x + 110) 121 $c.m 2 16 $c.a
        Add-S ($c.x + 76) 156 $c.m 1 30 '#FFFFFF'
    }
    Add-S 76 226 2 2 15 '#FFFFFF'
    Add-S 252 226 5 1 14 '#FFFFFF'
}
Build-Theme 'DayNight' $YH 134 $dnUi $dnEl $dnBg 0.3
