param(
    [string]$OutDir,
    [int]$Frames = 240,
    [string]$Only = '',
    [string]$LibDir = $PSScriptRoot
)
# Wizard-school themes (original artwork). Loads helpers from the earlier scripts without rebuilding their themes.
$myOnly8 = $Only
. (Join-Path $LibDir 'makethemes7.ps1') -OutDir $OutDir -Frames $Frames -Only '__none__' -LibDir $LibDir
$Only = $myOnly8

# =====================================================================
# 22. WIZARD CASTLE (castle under the moon, broom rider)
# =====================================================================
$rndZ = New-Object Random(934)
$wcSky = New-Layer
Put-VGrad $wcSky.g 0 $H @('#060A22', '#1A1A4E', '#3A2A6E') ([single[]]@(0, 0.5, 1))
Put-Blob $wcSky.g 244 62 90 90 (Get-C 150 '#9FB8FF')
Put-Dot $wcSky.g (Get-C 255 '#F4F1DC') 214 32 60 60
foreach ($cr in @(@(228, 48, 9), @(250, 66, 6), @(236, 72, 4), @(256, 44, 5))) { Put-Dot $wcSky.g (Get-C 255 '#DDD8BE') $cr[0] $cr[1] $cr[2] $cr[2] }
$wcSky.g.Dispose()
$wcCastle = New-Layer
$kg = $wcCastle.g
$ink = Get-C 255 '#0A0918'
Put-Ridge $kg (Get-C 255 '#151238') 128 10 38 5 13 0.2
Put-Poly $kg $ink @(150, 142, 322, 142, 322, 244, 120, 244, 136, 170)
Put-Fill $kg '#0A0918' 255 204 96 60 46; Put-Fill $kg '#0A0918' 255 264 106 36 36
for ($bx = 204; $bx -lt 264; $bx += 8) { Put-Fill $kg '#0A0918' 255 $bx 92 4 4 }
foreach ($tw in @(@(190, 80, 16), @(220, 62, 18), @(250, 84, 14), @(298, 90, 12), @(172, 106, 12))) {
    Put-Fill $kg '#0A0918' 255 $tw[0] $tw[1] $tw[2] (142 - $tw[1])
    Put-Poly $kg $ink @(($tw[0] - 3), $tw[1], ($tw[0] + $tw[2] / 2), ($tw[1] - $tw[2] - 8), ($tw[0] + $tw[2] + 3), $tw[1])
    Put-Line $kg $ink 1 ($tw[0] + $tw[2] / 2) ($tw[1] - $tw[2] - 8) ($tw[0] + $tw[2] / 2) ($tw[1] - $tw[2] - 14)
}
$wcWin = New-Object Collections.ArrayList
foreach ($wn in @(@(196, 92), @(196, 110), @(227, 76), @(227, 92), @(227, 110), @(255, 96), @(255, 114), @(302, 102), @(176, 116), @(212, 104), @(240, 104), @(212, 122), @(240, 122), @(272, 114), @(286, 114), @(279, 126))) {
    if ($rndZ.Next(3) -eq 0) { [void]$wcWin.Add(@{ x = $wn[0]; y = $wn[1]; k = $rndZ.Next(1, 5); p = $rndZ.NextDouble() }) }
    else { Put-Fill $kg '#FFD27A' 255 $wn[0] $wn[1] 3 5 }
}
$kg.Dispose()
$wcStars = 1..70 | ForEach-Object { @{ x = $rndZ.Next(0, $W); y = $rndZ.Next(0, 132); s = 0.9 + $rndZ.NextDouble() * 1.3; k = $rndZ.Next(1, 5); p = $rndZ.NextDouble() } }
$wcClouds = 1..4 | ForEach-Object { @{ x0 = $rndZ.NextDouble(); y = $rndZ.Next(56, 110); rx = $rndZ.Next(50, 80); ry = $rndZ.Next(5, 9) } }
$wcBg = {
    param($g, $t)
    $g.DrawImageUnscaled($wcSky.bmp, 0, 0)
    foreach ($s in $wcStars) {
        $al = [int](60 + 190 * (0.5 + 0.5 * [Math]::Sin($TAU * ($s.k * $t + $s.p))))
        Put-Dot $g ([Drawing.Color]::FromArgb($al, 255, 255, 255)) $s.x $s.y $s.s $s.s
    }
    foreach ($c in $wcClouds) { Put-Blob $g ((Get-Frac ($c.x0 + $t)) * ($W + 2 * $c.rx) - $c.rx) $c.y $c.rx $c.ry (Get-C 120 '#8A7CC8') }
    # broom rider crossing the moon
    $rx = (Get-Frac ($t + 0.45)) * ($W + 60) - 30
    $ry = 84 - 34 * [Math]::Sin([Math]::PI * $rx / $W)
    $ink2 = Get-C 255 '#0A0918'
    Put-Line $g $ink2 1.6 ($rx - 10) ($ry + 2) ($rx + 9) ($ry - 1)
    Put-Poly $g $ink2 @(($rx - 10), ($ry + 2), ($rx - 18), ($ry - 1), ($rx - 18), ($ry + 6))
    Put-Poly $g $ink2 @(($rx - 1), ($ry - 7), ($rx - 12), ($ry - 6), ($rx - 3), ($ry + 1))
    Put-Dot $g $ink2 ($rx - 3) ($ry - 7) 6 8; Put-Dot $g $ink2 ($rx + 1) ($ry - 11) 4.5 4.5
    Put-Poly $g $ink2 @(($rx + 0.5), ($ry - 10), ($rx + 4), ($ry - 17), ($rx + 6), ($ry - 9))
    $g.DrawImageUnscaled($wcCastle.bmp, 0, 0)
    foreach ($wn in $wcWin) { if ([Math]::Sin($TAU * ($wn.k * $t + $wn.p)) -gt -0.2) { Put-Fill $g '#FFD27A' 255 $wn.x $wn.y 3 5 } }
}
$wcCards = @(@{ x = 6; t = 'CPU'; a = '#FFD27A'; m = 0 }, @{ x = 163; t = 'GPU'; a = '#B9A6FF'; m = 1 })
$wcUi = {
    param($g)
    $ft = [Drawing.Color]::FromArgb(150, 10, 8, 34); $fb = [Drawing.Color]::FromArgb(190, 5, 4, 18)
    foreach ($c in $wcCards) {
        Put-Panel $g $c.x 142 151 66 12 $ft $fb (Get-C 150 $c.a) (Get-C 255 $c.a)
        Put-Chip $g $c.t $c.a ($c.x + 8) 149 40 17 9 '#120A2A'
    }
    Put-Panel $g 6 211 308 26 8 $ft $fb $edge $null
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#FFD27A') 15 224.5 'L'
    Put-Text $g 'FAN' 'Segoe UI' 10 (Get-C 255 '#B9A6FF') 150 224.5 'L'
}
$wcEl = {
    Add-Clock 92 30 34 '#FFFFFF' 52 66 12 '#FFD27A' 126 66 14 '#FFFFFF'
    foreach ($c in $wcCards) {
        Add-S ($c.x + 28) 190 $c.m 2 14 $c.a
        Add-S ($c.x + 98) 176 $c.m 1 31 '#FFFFFF'
    }
    Add-S 82 224 2 2 14 '#FFFFFF'
    Add-S 244 224 5 1 13 '#FFFFFF'
}
Build-Theme 'WizardCastle' $YH 134 $wcUi $wcEl $wcBg 0.28

# =====================================================================
# 23. CANDLE HALL (floating candles, four colour banners)
# =====================================================================
$chLayer = New-Layer
$hg = $chLayer.g
Put-VGrad $hg 0 $H @('#070A20', '#12101E', '#1C1522') ([single[]]@(0, 0.4, 1))
foreach ($wx in 60, 160, 260) {
    Put-Dot $hg (Get-C 255 '#131C40') ($wx - 22) 62 44 44; Put-Fill $hg '#131C40' 255 ($wx - 22) 84 44 110
    Put-Blob $hg $wx 120 20 60 (Get-C 110 '#3A56A8')
    Put-Fill $hg '#0A0C1A' 255 ($wx - 0.5) 64 1.5 130; Put-Fill $hg '#0A0C1A' 255 ($wx - 22) 110 44 1.5; Put-Fill $hg '#0A0C1A' 255 ($wx - 22) 150 44 1.5
}
Put-Fill $hg '#0C0A12' 255 0 194 $W 46
$chBanners = @(@(40, '#7F0909', '#D3A625'), @(120, '#1A472A', '#B8B8B8'), @(200, '#0E1A40', '#A67C3D'), @(280, '#ECB939', '#1A1A1A'))
foreach ($bn in $chBanners) {
    $bx = $bn[0]
    Put-Poly $hg (Get-C 255 $bn[1]) @(($bx - 23), 0, ($bx + 23), 0, ($bx + 23), 46, $bx, 58, ($bx - 23), 46)
    Put-Poly $hg (Get-C 255 $bn[2]) @(($bx - 23), 0, ($bx - 18), 0, ($bx - 18), 48.5, ($bx - 23), 46)
    Put-Poly $hg (Get-C 255 $bn[2]) @(($bx + 18), 0, ($bx + 23), 0, ($bx + 23), 46, ($bx + 18), 48.5)
    Put-Poly $hg (Get-C 255 $bn[2]) @($bx, 14, ($bx + 9), 25, $bx, 36, ($bx - 9), 25)
}
Put-Fill $hg '#3A2A14' 255 0 0 $W 3
$hg.Dispose()
$rndH = New-Object Random(17)
$chCandles = @(@(12, 86), @(30, 152), @(152, 74), @(160, 132), @(170, 184), @(308, 92), @(292, 158), @(18, 188), @(302, 190), @(146, 176), @(176, 96), @(6, 126), @(314, 130), @(100, 188), @(224, 190), @(136, 104)) | ForEach-Object {
    @{ x = $_[0]; y = $_[1]; amp = 3 + $rndH.NextDouble() * 4; k = $rndH.Next(1, 3); p = $rndH.NextDouble(); k2 = $rndH.Next(5, 12); p2 = $rndH.NextDouble() }
}
$chStars = 1..40 | ForEach-Object { @{ x = $rndH.Next(0, $W); y = $rndH.Next(60, 196); k = $rndH.Next(1, 5); p = $rndH.NextDouble() } }
$chBg = {
    param($g, $t)
    $g.DrawImageUnscaled($chLayer.bmp, 0, 0)
    foreach ($s in $chStars) { Put-Dot $g ([Drawing.Color]::FromArgb([int](30 + 110 * (0.5 + 0.5 * [Math]::Sin($TAU * ($s.k * $t + $s.p)))), 255, 240, 200)) $s.x $s.y 1.2 1.2 }
    foreach ($c in $chCandles) {
        $y = $c.y + $c.amp * [Math]::Sin($TAU * ($c.k * $t + $c.p))
        $fl = 0.5 + 0.5 * [Math]::Sin($TAU * ($c.k2 * $t + $c.p2))
        Put-Blob $g $c.x ($y - 5) (15 + 3 * $fl) (15 + 3 * $fl) ([Drawing.Color]::FromArgb([int](120 + 50 * $fl), 255, 196, 110))
        Put-Fill $g '#F3E9D2' 255 ($c.x - 2) $y 4 13; Put-Fill $g '#C9BB9A' 255 ($c.x + 1) $y 1 13
        Put-Flame $g '#FFB347' $c.x $y 2.4 (7 + 2 * $fl) (0.8 * [Math]::Sin($TAU * ($c.k2 * $t)))
        Put-Flame $g '#FFF2B0' $c.x $y 1.2 (4 + $fl) 0
    }
}
$chUi = {
    param($g)
    Put-Text $g 'CPU' 'Segoe UI' 13 (Get-C 255 '#F0D58A') 80 76
    Put-Text $g 'GPU' 'Segoe UI' 13 (Get-C 255 '#F0D58A') 240 76
    Put-Panel $g 6 198 308 38 9 ([Drawing.Color]::FromArgb(190, 14, 10, 8)) ([Drawing.Color]::FromArgb(220, 8, 6, 4)) (Get-C 160 '#D3A625') $null
    Put-Fill $g '#D3A625' 110 104 205 1 24; Put-Fill $g '#D3A625' 110 216 205 1 24
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#F0D58A') 224 217.5 'L'
}
$chEl = {
    Add-El 1 2 160 216 0 0 25 '#FFFFFF' '18:04' '18:04'
    Add-El 3 3 56 217 0 0 16 '#F0D58A' '12/05' '12/05'
    Add-S 80 117 0 1 38 '#FFFFFF';  Add-S 80 163 0 2 22 '#F0D58A'
    Add-S 240 117 1 1 38 '#FFFFFF'; Add-S 240 163 1 2 22 '#F0D58A'
    Add-S 284 217 2 2 15 '#FFFFFF'
}
Build-Theme 'CandleHall' $YH 134 $chUi $chEl $chBg 0.2

# =====================================================================
# 24. PARCHMENT MAP (ink on parchment, wandering footprints)
# =====================================================================
$rndM2 = New-Object Random(1971)
$pmLayer = New-Layer
$mg = $pmLayer.g
$mg.Clear((Get-C 255 '#E8D5A2'))
for ($i = 0; $i -lt 46; $i++) { Put-Blob $mg ($rndM2.Next(0, $W)) ($rndM2.Next(0, $H)) ($rndM2.Next(18, 60)) ($rndM2.Next(12, 40)) (Get-C ($rndM2.Next(30, 70)) '#C2A56A') }
foreach ($cn in @(@(0, 0), @(320, 0), @(0, 240), @(320, 240), @(160, 0), @(160, 240), @(0, 120), @(320, 120))) { Put-Blob $mg $cn[0] $cn[1] 90 70 (Get-C 110 '#8A6A3A') }
$inkHex = '#4A2E14'
$ip = New-Object Drawing.Pen((Get-C 255 $inkHex), 1.6); $ip2 = New-Object Drawing.Pen((Get-C 200 $inkHex), 0.8)
$mg.DrawRectangle($ip, 4, 4, 311, 231); $mg.DrawRectangle($ip2, 8, 8, 303, 223)
foreach ($rx0 in 14, 170) {
    $mg.DrawRectangle($ip, $rx0, 66, 136, 106); $mg.DrawRectangle($ip2, ($rx0 + 4), 70, 128, 98)
    for ($hx = $rx0 + 4; $hx -lt $rx0 + 132; $hx += 6) { $mg.DrawLine($ip2, $hx, 66, ($hx + 4), 70); $mg.DrawLine($ip2, $hx, 168, ($hx + 4), 172) }
}
$ip2.DashStyle = 'Dash'
$mg.DrawLine($ip2, 14, 58, 306, 58); $mg.DrawLine($ip2, 160, 62, 160, 180); $mg.DrawLine($ip2, 14, 186, 306, 186)
$ip2.DashStyle = 'Solid'
$mg.DrawLine($ip, 14, 50, 96, 50); $mg.DrawLine($ip, 224, 50, 306, 50)
$mg.DrawEllipse($ip2, 148, 201, 24, 24)
Put-Poly $mg (Get-C 255 $inkHex) @(160, 198, 163, 210, 160, 213, 157, 210)
Put-Poly $mg (Get-C 150 $inkHex) @(160, 228, 163, 216, 160, 213, 157, 216)
Put-Poly $mg (Get-C 150 $inkHex) @(145, 213, 157, 210, 160, 213, 157, 216); Put-Poly $mg (Get-C 150 $inkHex) @(175, 213, 163, 210, 160, 213, 163, 216)
$ip.Dispose(); $ip2.Dispose(); $mg.Dispose()
$pmPaths = @(
    @{ x1 = 12;  y1 = 58;  x2 = 308; y2 = 58;  p = 0.0 },
    @{ x1 = 160; y1 = 60;  x2 = 160; y2 = 184; p = 0.4 },
    @{ x1 = 308; y1 = 186; x2 = 12;  y2 = 186; p = 0.7 }
)
$pmBg = {
    param($g, $t)
    $g.DrawImageUnscaled($pmLayer.bmp, 0, 0)
    foreach ($pa in $pmPaths) {
        $dx = $pa.x2 - $pa.x1; $dy = $pa.y2 - $pa.y1; $len = [Math]::Sqrt($dx * $dx + $dy * $dy)
        $ux = $dx / $len; $uy = $dy / $len
        $head = (Get-Frac ($t + $pa.p)) * ($len + 70)
        $n = [int]($len / 10)
        for ($i = 0; $i -le $n; $i++) {
            $sdist = $i * 10
            $age = $head - $sdist
            if ($age -lt 0 -or $age -gt 70) { continue }
            $al = [int](230 * (1 - $age / 70))
            $side = if ($i % 2) { 3 } else { -3 }
            $fx = $pa.x1 + $ux * $sdist - $uy * $side; $fy = $pa.y1 + $uy * $sdist + $ux * $side
            $fw = 3.4 + 2.6 * [Math]::Abs($ux); $fh2 = 3.4 + 2.6 * [Math]::Abs($uy)
            Put-Dot $g (Get-C $al '#3A2412') ($fx - $fw / 2) ($fy - $fh2 / 2) $fw $fh2
            Put-Dot $g (Get-C $al '#3A2412') ($fx - $ux * 4.4 - 1.3) ($fy - $uy * 4.4 - 1.3) 2.6 2.6
        }
    }
}
$pmUi = {
    param($g)
    $ik = Get-C 255 '#4A2E14'
    Put-Text $g 'CPU' 'Times New Roman' 12 $ik 82 84
    Put-Text $g 'GPU' 'Times New Roman' 12 $ik 238 84
    Put-Text $g 'RAM' 'Times New Roman' 10 $ik 16 214 'L'
    Put-Text $g 'FAN' 'Times New Roman' 10 $ik 180 214 'L'
}
$pmEl = {
    Add-Clock 160 30 31 '#3A2412' 52 31 11 '#7A2E1A' 270 31 14 '#3A2412'
    Add-S 82 119 0 1 31 '#3A2412';  Add-S 82 153 0 2 17 '#7A2E1A'
    Add-S 238 119 1 1 31 '#3A2412'; Add-S 238 153 1 2 17 '#7A2E1A'
    Add-S 86 214 2 2 16 '#3A2412'
    Add-S 266 214 5 1 13 '#3A2412'
}
Build-Theme 'ParchmentMap' 'Times New Roman' 0 $pmUi $pmEl $pmBg 0.3

# =====================================================================
# 25. POTION LAB (bubbling cauldron)
# =====================================================================
$rndP2 = New-Object Random(394)
$plLayer = New-Layer
$pg2 = $plLayer.g
$pg2.Clear((Get-C 255 '#12181C'))
$pg2.SmoothingMode = 'None'; $pg2.PixelOffsetMode = 'None'
for ($row = 0; $row -lt 15; $row++) {
    $off = if ($row % 2) { -16 } else { 0 }
    for ($bx = $off; $bx -lt $W; $bx += 32) {
        Put-Fill $pg2 (@('#161D22', '#1A2228', '#131A1E', '#182026')[$rndP2.Next(0, 4)]) 255 ($bx + 1) ($row * 16 + 1) 30 14
    }
}
$pg2.SmoothingMode = 'AntiAlias'; $pg2.PixelOffsetMode = 'HighQuality'
foreach ($cn in @(@(0, 0), @(320, 0), @(0, 240), @(320, 240))) { Put-Blob $pg2 $cn[0] $cn[1] 150 120 ([Drawing.Color]::FromArgb(170, 0, 0, 0)) }
foreach ($sx in 6, 222) {
    Put-Fill $pg2 '#3A2A1C' 255 $sx 198 92 4; Put-Fill $pg2 '#241A10' 255 $sx 202 92 2
    $bi = 0
    foreach ($hex in @('#B45CFF', '#FF5C8A', '#5CC8FF', '#FFD15C')) {
        $bcx = $sx + 12 + 22 * $bi
        Put-Blob $pg2 $bcx 186 14 14 (Get-C 110 $hex)
        if ($bi % 2 -eq 0) { Put-Dot $pg2 (Get-C 235 $hex) ($bcx - 7) 183 14 15; Put-Fill $pg2 $hex 235 ($bcx - 2) 175 4 9 }
        else { Put-RR $pg2 (Get-C 235 $hex) ($bcx - 5) 178 10 20 2; Put-Fill $pg2 $hex 235 ($bcx - 2) 172 4 7 }
        Put-Fill $pg2 '#6A4A2A' 255 ($bcx - 2.5) ($(if ($bi % 2 -eq 0) { 172 } else { 169 })) 5 3
        Put-Fill $pg2 '#FFFFFF' 110 ($bcx - 4) 186 1.5 6
        $bi++
    }
}
Put-Dot $pg2 (Get-C 255 '#08080A') 114 184 92 62
Put-Dot $pg2 (Get-C 255 '#202028') 110 178 100 20
$pg2.Dispose()
$plBub = 1..16 | ForEach-Object { @{ dx = $rndP2.Next(-34, 35); p = $rndP2.NextDouble(); k = $rndP2.Next(1, 4); s = 3 + $rndP2.NextDouble() * 6; k2 = $rndP2.Next(1, 4) } }
$plPop = 1..7 | ForEach-Object { @{ dx = $rndP2.Next(-32, 33); p = $rndP2.NextDouble(); k = $rndP2.Next(2, 6) } }
$plSpark = 1..14 | ForEach-Object { @{ x = $rndP2.Next(96, 224); y = $rndP2.Next(20, 170); k = $rndP2.Next(1, 5); p = $rndP2.NextDouble() } }
$plBg = {
    param($g, $t)
    $g.DrawImageUnscaled($plLayer.bmp, 0, 0)
    $pulse = 0.5 + 0.5 * [Math]::Sin($TAU * 3 * $t)
    Put-Blob $g 160 184 (110 + 10 * $pulse) (70 + 8 * $pulse) ([Drawing.Color]::FromArgb([int](120 + 50 * $pulse), 70, 255, 140))
    for ($i = 0; $i -lt 7; $i++) {
        $pr = Get-Frac ($t + $i / 7.0)
        $sz = 16 + 46 * $pr
        Put-Blob $g (160 + 22 * [Math]::Sin($TAU * ($t + $i * 0.3)) * $pr) (178 - 150 * $pr) $sz ($sz * 0.8) ([Drawing.Color]::FromArgb([int](110 * (1 - $pr)), 110, 255, 170))
    }
    Put-Dot $g (Get-C 255 '#3DF58A') 117 181 86 13
    Put-Dot $g (Get-C 255 '#B6FFD0') 132 183 40 5
    foreach ($b in $plPop) {
        $pr = Get-Frac ($b.k * $t + $b.p)
        $sz = 2 + 7 * $pr
        $pen = New-Object Drawing.Pen([Drawing.Color]::FromArgb([int](255 * (1 - $pr * $pr)), 220, 255, 230), 1.2)
        $g.DrawEllipse($pen, [single](160 + $b.dx - $sz / 2), [single](186 - $sz * 0.7), [single]$sz, [single]$sz); $pen.Dispose()
    }
    foreach ($b in $plBub) {
        $pr = Get-Frac ($b.k * $t + $b.p)
        $x = 160 + $b.dx + 5 * [Math]::Sin($TAU * ($b.k2 * $t + $b.p))
        $y = 180 - 120 * $pr
        $pen = New-Object Drawing.Pen([Drawing.Color]::FromArgb([int](210 * (1 - $pr)), 150, 255, 190), 1.2)
        $g.DrawEllipse($pen, [single]$x, [single]$y, [single]$b.s, [single]$b.s); $pen.Dispose()
    }
    foreach ($s in $plSpark) {
        $v = [Math]::Sin($TAU * ($s.k * $t + $s.p))
        if ($v -gt 0.3) {
            $sz = 4 * $v; $cc = [Drawing.Color]::FromArgb([int](255 * $v), 230, 255, 200)
            Put-Line $g $cc 1 ($s.x - $sz) $s.y ($s.x + $sz) $s.y; Put-Line $g $cc 1 $s.x ($s.y - $sz) $s.x ($s.y + $sz)
        }
    }
}
$plCards = @(@{ x = 6; t = 'CPU'; a = '#7CFF9E'; m = 0 }, @{ x = 163; t = 'GPU'; a = '#C58BFF'; m = 1 })
$plUi = {
    param($g)
    $ft = [Drawing.Color]::FromArgb(150, 6, 14, 12); $fb = [Drawing.Color]::FromArgb(190, 3, 8, 7)
    foreach ($c in $plCards) {
        Put-Panel $g $c.x 58 151 80 12 $ft $fb (Get-C 150 $c.a) (Get-C 255 $c.a)
        Put-Chip $g $c.t $c.a ($c.x + 9) 66 42 18 9.5 '#06140C'
    }
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#7CFF9E') 8 222 'L'
    Put-Text $g 'FAN' 'Segoe UI' 10 (Get-C 255 '#C58BFF') 212 222 'L'
}
$plEl = {
    Add-Clock 98 29 34 '#FFFFFF' 252 17 12 '#7CFF9E' 252 41 15 '#FFFFFF'
    foreach ($c in $plCards) {
        Add-S ($c.x + 110) 75 $c.m 2 17 $c.a
        Add-S ($c.x + 75) 111 $c.m 1 32 '#FFFFFF'
    }
    Add-S 66 222 2 2 15 '#FFFFFF'
    Add-S 280 222 5 1 10.5 '#FFFFFF'
}
Build-Theme 'PotionLab' $YH 134 $plUi $plEl $plBg 0.25
