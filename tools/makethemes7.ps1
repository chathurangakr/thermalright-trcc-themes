param(
    [string]$OutDir,
    [int]$Frames = 240,
    [string]$Only = '',
    [string]$LibDir = $PSScriptRoot
)
# Fourth batch of big-text themes. Loads helpers from the earlier scripts without rebuilding their themes.
$myOnly7 = $Only
. (Join-Path $LibDir 'makethemes6.ps1') -OutDir $OutDir -Frames $Frames -Only '__none__' `
    -Lib5 (Join-Path $LibDir 'makethemes5.ps1') -Lib4 (Join-Path $LibDir 'makethemes4.ps1') `
    -Lib3 (Join-Path $LibDir 'makethemes3.ps1') -Lib2 (Join-Path $LibDir 'makethemes2.ps1')
$Only = $myOnly7

function Put-RR($g, $color, [single]$x, [single]$y, [single]$wd, [single]$ht, [single]$r) {
    $path = New-RR $x $y $wd $ht $r
    $b = New-Object Drawing.SolidBrush($color); $g.FillPath($b, $path); $b.Dispose(); $path.Dispose()
}
function Put-Line($g, $color, [single]$wd, [single]$x1, [single]$y1, [single]$x2, [single]$y2) {
    $pen = New-Object Drawing.Pen($color, $wd); $pen.StartCap = 'Round'; $pen.EndCap = 'Round'
    $g.DrawLine($pen, $x1, $y1, $x2, $y2); $pen.Dispose()
}

# =====================================================================
# 18. REACTOR HUD (sci-fi, spinning rings)
# =====================================================================
$rhLayer = New-Layer
$rg = $rhLayer.g
$rg.Clear((Get-C 255 '#02060C'))
for ($yy = 6; $yy -lt $H; $yy += 12) { for ($xx = 6; $xx -lt $W; $xx += 12) { Put-Fill $rg '#19E3FF' 38 $xx $yy 1 1 } }
$rg.Dispose()
$rhCores = @(@{ cx = 84; hex = '#19E3FF'; t = 'CPU'; m = 0; dir = 1 }, @{ cx = 236; hex = '#FF9F1C'; t = 'GPU'; m = 1; dir = -1 })
$rhCy = 124
function Put-Arcs($g, [double]$cx, [double]$cy, [double]$r, $color, [single]$wd, [double]$rot, [int[]]$arcs, [bool]$dash) {
    $pen = New-Object Drawing.Pen($color, $wd)
    if ($dash) { $pen.DashStyle = 'Dash' }
    $g.TranslateTransform([single]$cx, [single]$cy); $g.RotateTransform([single]$rot)
    for ($i = 0; $i -lt $arcs.Length; $i += 2) { $g.DrawArc($pen, [single](-$r), [single](-$r), [single](2 * $r), [single](2 * $r), $arcs[$i], $arcs[$i + 1]) }
    $g.ResetTransform(); $pen.Dispose()
}
$rhBg = {
    param($g, $t)
    $g.DrawImageUnscaled($rhLayer.bmp, 0, 0)
    $sy = (Get-Frac $t) * ($H + 80) - 40
    $sb = New-Object Drawing.Drawing2D.LinearGradientBrush((New-P 0 ($sy - 31)), (New-P 0 ($sy + 1)), [Drawing.Color]::FromArgb(0, 25, 227, 255), [Drawing.Color]::FromArgb(60, 25, 227, 255))
    $g.FillRectangle($sb, 0, [single]($sy - 30), $W, 30); $sb.Dispose()
    foreach ($c in $rhCores) {
        $pulse = 0.5 + 0.5 * [Math]::Sin($TAU * 2 * $t)
        Put-Blob $g $c.cx $rhCy 92 92 (Get-C ([int](70 + 40 * $pulse)) $c.hex)
        Put-Arcs $g $c.cx $rhCy 70 (Get-C 255 $c.hex) 4 ($c.dir * 360 * $t) @(0, 70, 120, 70, 240, 70) $false
        Put-Arcs $g $c.cx $rhCy 62 (Get-C 190 $c.hex) 1.5 (-$c.dir * 360 * $t) @(0, 360) $true
        Put-Arcs $g $c.cx $rhCy 54 (Get-C 170 '#FFFFFF') 3 ($c.dir * 720 * $t) @(0, 120, 180, 120) $false
    }
    $px = 20 + (Get-Frac (2 * $t)) * 280
    $pb = New-Object Drawing.Drawing2D.LinearGradientBrush((New-P ($px - 41) 0), (New-P ($px + 1) 0), [Drawing.Color]::FromArgb(0, 255, 255, 255), [Drawing.Color]::FromArgb(255, 255, 255, 255))
    $g.FillRectangle($pb, [single]($px - 40), 45, 40, 2); $pb.Dispose()
}
$rhUi = {
    param($g)
    Put-Fill $g '#19E3FF' 110 12 45 296 1
    foreach ($bk in @(@(4, 4, 1, 1), @(315, 4, -1, 1), @(4, 235, 1, -1), @(315, 235, -1, -1))) {
        Put-Line $g (Get-C 255 '#19E3FF') 2 $bk[0] $bk[1] ($bk[0] + 14 * $bk[2]) $bk[1]
        Put-Line $g (Get-C 255 '#19E3FF') 2 $bk[0] $bk[1] $bk[0] ($bk[1] + 14 * $bk[3])
    }
    foreach ($c in $rhCores) {
        Put-Dot $g ([Drawing.Color]::FromArgb(240, 3, 8, 16)) ($c.cx - 48) ($rhCy - 48) 96 96
        $pen = New-Object Drawing.Pen((Get-C 150 $c.hex), 1); $g.DrawEllipse($pen, ($c.cx - 48), ($rhCy - 48), 96, 96); $pen.Dispose()
        Put-Text $g $c.t 'Segoe UI' 10 (Get-C 255 $c.hex) $c.cx ($rhCy - 33)
    }
    Put-Panel $g 6 205 308 30 4 ([Drawing.Color]::FromArgb(210, 3, 10, 20)) ([Drawing.Color]::FromArgb(230, 2, 6, 12)) (Get-C 140 '#19E3FF') $null
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#19E3FF') 15 220.5 'L'
    Put-Text $g 'FAN' 'Segoe UI' 10 (Get-C 255 '#FF9F1C') 150 220.5 'L'
}
$rhEl = {
    Add-Clock 160 23 24 '#FFFFFF' 52 24 11 '#7FF0FF' 270 23 14 '#FFD08A'
    foreach ($c in $rhCores) {
        Add-S $c.cx ($rhCy - 2) $c.m 1 29 '#FFFFFF'
        Add-S $c.cx ($rhCy + 31) $c.m 2 16 $c.hex
    }
    Add-S 82 220 2 2 15 '#FFFFFF'
    Add-S 244 220 5 1 14 '#FFFFFF'
}
Build-Theme 'ReactorHUD' $YH 134 $rhUi $rhEl $rhBg 0.22

# =====================================================================
# 19. SNOW CABIN (winter night, northern lights)
# =====================================================================
$rndW = New-Object Random(1225)
$scSky = New-Layer
Put-VGrad $scSky.g 0 $H @('#050D20', '#0E2348', '#1D3F70') ([single[]]@(0, 0.5, 1))
for ($i = 0; $i -lt 60; $i++) { Put-Dot $scSky.g ([Drawing.Color]::FromArgb($rndW.Next(90, 230), 255, 255, 255)) ($rndW.Next(0, $W)) ($rndW.Next(0, 150)) 1.3 1.3 }
$scSky.g.Dispose()
$scLand = New-Layer
$lg = $scLand.g
Put-Ridge $lg (Get-C 255 '#1B3560') 162 14 40 6 13 0.4
Put-Ridge $lg (Get-C 255 '#8FAFD6') 192 5 46 2 15 1.1
foreach ($tx in 10, 34, 62, 92, 226, 254, 284, 310) {
    $th = $rndW.Next(40, 64); $tb = $rndW.Next(198, 206)
    Put-Pine $lg $tx $tb $th (Get-C 255 '#0B2626')
    Put-Pine $lg $tx ($tb - $th + $th * 0.34) ($th * 0.34) (Get-C 255 '#E6F1FF')
}
Put-Fill $lg '#4A2A1A' 255 128 170 64 32
for ($ly = 176; $ly -lt 200; $ly += 6) { Put-Fill $lg '#35200F' 255 128 $ly 64 1 }
Put-Fill $lg '#3A2014' 255 178 148 9 16
Put-Fill $lg '#EAF4FF' 255 177 146 11 3
Put-Poly $lg (Get-C 255 '#2E1A0E') @(118, 173, 160, 147, 202, 173)
Put-Poly $lg (Get-C 255 '#EAF4FF') @(120, 169, 160, 144, 200, 169, 194, 169, 160, 150, 126, 169)
Put-Fill $lg '#1E1008' 255 154 182 12 20
Put-Ridge $lg (Get-C 255 '#C4D9F2') 203 3 30 1 9 2.0
$lg.Dispose()
$scFlakes = 1..80 | ForEach-Object { @{ x = $rndW.Next(0, $W); p = $rndW.NextDouble(); k = $rndW.Next(1, 3); s = 1.4 + $rndW.NextDouble() * 1.8; sw = 4 + $rndW.NextDouble() * 10; k2 = $rndW.Next(1, 4); p2 = $rndW.NextDouble() } }
$scBg = {
    param($g, $t)
    $g.DrawImageUnscaled($scSky.bmp, 0, 0)
    for ($i = 0; $i -lt 5; $i++) {
        $ax = 40 + 60 * $i + 28 * [Math]::Sin($TAU * ($t + $i * 0.21))
        $ay = 60 + 18 * [Math]::Sin($TAU * (2 * $t + $i * 0.37))
        $hex = if ($i % 2) { '#8A6CFF' } else { '#3DFFB0' }
        Put-Blob $g $ax $ay 70 (40 + 10 * [Math]::Sin($TAU * ($t + $i * 0.5))) (Get-C ([int](95 + 35 * [Math]::Sin($TAU * (2 * $t + $i)))) $hex)
    }
    $g.DrawImageUnscaled($scLand.bmp, 0, 0)
    $fl = 0.5 + 0.5 * [Math]::Sin($TAU * 6 * $t)
    foreach ($wx in 134, 174) {
        Put-Blob $g ($wx + 6) 183 20 16 ([Drawing.Color]::FromArgb([int](150 + 50 * $fl), 255, 190, 80))
        Put-Fill $g '#FFD98A' 255 $wx 178 12 10
        Put-Fill $g '#6A3A18' 255 ($wx + 5.5) 178 1 10
    }
    for ($i = 0; $i -lt 5; $i++) {
        $pr = Get-Frac ($t + $i / 5.0)
        $sz = 5 + 12 * $pr
        Put-Dot $g ([Drawing.Color]::FromArgb([int](120 * (1 - $pr)), 220, 230, 245)) (182 + 12 * $pr + 4 * [Math]::Sin($TAU * (2 * $t + $i)) - $sz / 2) (146 - 44 * $pr - $sz / 2) $sz $sz
    }
    foreach ($f in $scFlakes) {
        $pr = Get-Frac ($f.k * $t + $f.p)
        $y = -6 + $pr * ($H + 12)
        $x = $f.x + $f.sw * [Math]::Sin($TAU * ($f.k2 * $t + $f.p2))
        Put-Dot $g ([Drawing.Color]::FromArgb(230, 255, 255, 255)) $x $y $f.s $f.s
    }
}
$scCards = @(@{ x = 6; t = 'CPU'; a = '#BFE4FF'; m = 0 }, @{ x = 163; t = 'GPU'; a = '#B8FFD9'; m = 1 })
$scUi = {
    param($g)
    $ft = [Drawing.Color]::FromArgb(135, 6, 18, 44); $fb = [Drawing.Color]::FromArgb(175, 4, 10, 28)
    foreach ($c in $scCards) {
        Put-Panel $g $c.x 58 151 78 12 $ft $fb (Get-C 140 $c.a) (Get-C 255 $c.a)
        Put-Chip $g $c.t $c.a ($c.x + 9) 66 42 18 9.5 '#06142A'
    }
    Put-Panel $g 6 208 308 28 9 $ft $fb $edge $null
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#BFE4FF') 15 222.5 'L'
    Put-Text $g 'FAN' 'Segoe UI' 10 (Get-C 255 '#B8FFD9') 150 222.5 'L'
}
$scEl = {
    Add-Clock 98 29 34 '#FFFFFF' 252 17 12 '#B8FFD9' 252 41 15 '#FFFFFF'
    foreach ($c in $scCards) {
        Add-S ($c.x + 110) 75 $c.m 2 17 $c.a
        Add-S ($c.x + 75) 110 $c.m 1 32 '#FFFFFF'
    }
    Add-S 82 222 2 2 15 '#FFFFFF'
    Add-S 244 222 5 1 14 '#FFFFFF'
}
Build-Theme 'SnowCabin' $YH 134 $scUi $scEl $scBg 0.3

# =====================================================================
# 20. LOFI DESK (cozy room, stats on the monitor)
# =====================================================================
$rndL = New-Object Random(73)
$lfRoom = New-Layer
$rm = $lfRoom.g
Put-VGrad $rm 0 $H @('#2D2248', '#1D1632') ([single[]]@(0, 1))
Put-Blob $rm 232 110 130 110 (Get-C 70 '#5AA9FF')
Put-Blob $rm 70 170 90 60 (Get-C 70 '#FF9A5A')
# window
Put-RR $rm (Get-C 255 '#4A3A66') 10 16 126 112 4
Put-VGrad $rm 21 123 @('#0A0E2A', '#27306A') ([single[]]@(0, 1))
Put-Fill $rm '#2D2248' 255 0 21 15 102; Put-Fill $rm '#2D2248' 255 131 21 189 102
Put-RR $rm (Get-C 255 '#4A3A66') 10 16 126 5 2; Put-Fill $rm '#4A3A66' 255 10 16 5 112; Put-Fill $rm '#4A3A66' 255 131 16 5 112; Put-Fill $rm '#4A3A66' 255 10 123 126 5
Put-Blob $rm 106 42 22 22 (Get-C 120 '#BFD8FF'); Put-Dot $rm (Get-C 255 '#EEF4FF') 98 34 16 16
$bx = 15
while ($bx -lt 131) {
    $bw = [Math]::Min($rndL.Next(9, 18), 131 - $bx); $bh = $rndL.Next(14, 40)
    Put-Fill $rm '#141838' 255 $bx (123 - $bh) $bw $bh
    for ($wy = 123 - $bh + 3; $wy -lt 120; $wy += 5) { for ($wx = $bx + 2; $wx -lt $bx + $bw - 2; $wx += 4) { if ($rndL.Next(3) -eq 0) { Put-Fill $rm '#FFD27A' 255 $wx $wy 2 2 } } }
    $bx += $bw
}
$rm.Dispose()
$lfFront = New-Layer
$fr = $lfFront.g
Put-Fill $fr '#4A3A66' 255 72 21 3 102; Put-Fill $fr '#4A3A66' 255 15 70 116 3
Put-RR $fr (Get-C 255 '#5A4880') 6 126 134 7 3
# plant on the sill
Put-Fill $fr '#C96F4A' 255 114 114 12 12
foreach ($lf in @(@(120, 114, 112, 98), @(120, 114, 120, 94), @(120, 114, 128, 99), @(120, 114, 108, 106), @(120, 114, 132, 107))) { Put-Line $fr (Get-C 255 '#2CC98A') 3 $lf[0] $lf[1] $lf[2] $lf[3] }
# cat
$cat = Get-C 255 '#120D1C'
Put-Dot $fr $cat 26 100 30 28; Put-Dot $fr $cat 42 88 19 17
Put-Poly $fr $cat @(44, 92, 46, 82, 52, 90); Put-Poly $fr $cat @(52, 90, 58, 82, 60, 93)
# desk, monitor, clock, mug
Put-Fill $fr '#3B2618' 255 0 200 $W 40; Put-Fill $fr '#5E3E27' 255 0 200 $W 3
Put-Fill $fr '#15131F' 255 224 186 16 12; Put-RR $fr (Get-C 255 '#15131F') 196 195 72 7 3
Put-RR $fr (Get-C 255 '#15131F') 148 36 168 154 9
Put-RR $fr (Get-C 255 '#0B1322') 155 43 154 136 4
Put-Fill $fr '#22304A' 255 163 110.5 138 1
Put-RR $fr (Get-C 255 '#1A1422') 12 146 116 50 9
Put-RR $fr (Get-C 255 '#080509') 19 153 102 36 5
Put-Fill $fr '#1A1422' 255 22 196 10 4; Put-Fill $fr '#1A1422' 255 108 196 10 4
Put-RR $fr (Get-C 255 '#E8E0D0') 131 184 13 16 3
$hp = New-Object Drawing.Pen((Get-C 255 '#E8E0D0'), 2); $fr.DrawArc($hp, 140, 187, 8, 9, -90, 180); $hp.Dispose()
$fr.Dispose()
$lfRain = 1..46 | ForEach-Object { @{ x = $rndL.Next(15, 150); p = $rndL.NextDouble(); k = $rndL.Next(2, 5); len = $rndL.Next(6, 11) } }
$lfBulbs = '#FF6B6B', '#FFD166', '#6BE4FF', '#B8FFD9', '#FF9AD5'
$lfBg = {
    param($g, $t)
    $g.DrawImageUnscaled($lfRoom.bmp, 0, 0)
    $g.SetClip((New-Object Drawing.Rectangle(15, 21, 116, 102)))
    foreach ($r in $lfRain) {
        $y = 21 + (Get-Frac ($r.k * $t + $r.p)) * 116 - 8
        $x = $r.x - 0.2 * ($y - 21)
        Put-Line $g ([Drawing.Color]::FromArgb(140, 180, 215, 255)) 1 $x $y ($x - 0.2 * $r.len) ($y + $r.len)
    }
    $g.ResetClip()
    $g.DrawImageUnscaled($lfFront.bmp, 0, 0)
    # cat tail
    $sw = 7 * [Math]::Sin($TAU * 2 * $t)
    $pen = New-Object Drawing.Pen((Get-C 255 '#120D1C'), 4.5); $pen.StartCap = 'Round'; $pen.EndCap = 'Round'
    $g.DrawBezier($pen, 30, 124, 26, 134, [single](24 + $sw * 0.4), 140, [single](22 + $sw), 144); $pen.Dispose()
    # string lights
    $wire = New-Object Drawing.Pen((Get-C 255 '#0E0A18'), 1)
    for ($i = 0; $i -lt 13; $i++) {
        $x1 = $i * 26 - 4; $x2 = $x1 + 26
        $g.DrawBezier($wire, [single]$x1, 3, [single]($x1 + 8), 10, [single]($x2 - 8), 10, [single]$x2, 3)
        $on = 0.5 + 0.5 * [Math]::Sin($TAU * (2 * $t + $i * 0.31))
        $hex = $lfBulbs[$i % 5]
        Put-Blob $g ($x1 + 13) 10 9 9 (Get-C ([int](60 + 150 * $on)) $hex)
        Put-Dot $g (Get-C ([int](140 + 115 * $on)) $hex) ($x1 + 11) 8 4 5
    }
    $wire.Dispose()
    # mug steam
    for ($i = 0; $i -lt 2; $i++) {
        $pts = New-Object 'Collections.Generic.List[Drawing.PointF]'
        for ($j = 0; $j -le 6; $j++) { $pts.Add((New-P (135 + 5 * $i + 2.5 * [Math]::Sin($TAU * (2 * $t + $i * 0.5) + $j * 1.1)) (182 - $j * 3.4))) }
        $sp = New-Object Drawing.Pen([Drawing.Color]::FromArgb(120, 255, 255, 255), 1.3); $g.DrawCurve($sp, $pts.ToArray()); $sp.Dispose()
    }
}
$lfUi = {
    param($g)
    Put-Chip $g 'CPU' '#7FDBFF' 162 50 40 17 9 '#06142A'
    Put-Chip $g 'GPU' '#FFB58A' 162 116 40 17 9 '#2A1206'
    Put-Text $g 'RAM' 'Segoe UI' 10 (Get-C 255 '#FFD9A8') 186 222 'L'
}
$lfEl = {
    Add-Clock 70 171 24 '#FF6B5A' 40 222 11 '#E8D8C0' 106 222 14 '#FFFFFF'
    Add-S 274 59 0 2 15 '#7FDBFF';  Add-S 232 89 0 1 29 '#FFFFFF'
    Add-S 274 125 1 2 15 '#FFB58A'; Add-S 232 155 1 1 29 '#FFFFFF'
    Add-S 252 222 2 2 15 '#FFFFFF'
}
Build-Theme 'LofiDesk' $YH 134 $lfUi $lfEl $lfBg 0.1

# =====================================================================
# 21. CASSETTE (reels spin around the temperatures)
# =====================================================================
$ctLayer = New-Layer
$cg2 = $ctLayer.g
$cg2.Clear((Get-C 255 '#101016'))
$body = New-RR 3 3 314 234 14
$bb = New-Object Drawing.Drawing2D.LinearGradientBrush((New-P 0 2), (New-P 0 238), (Get-C 255 '#32323F'), (Get-C 255 '#1C1C26'))
$cg2.FillPath($bb, $body); $bb.Dispose()
$bp2 = New-Object Drawing.Pen((Get-C 255 '#55556A'), 1.5); $cg2.DrawPath($bp2, $body); $bp2.Dispose(); $body.Dispose()
foreach ($sc in @(@(12, 222), @(304, 222), @(12, 76), @(304, 76))) { Put-Dot $cg2 (Get-C 255 '#0C0C12') ($sc[0] - 3) ($sc[1] - 3) 7 7; Put-Line $cg2 (Get-C 255 '#6A6A80') 1 ($sc[0] - 2) ($sc[1] + 0.5) ($sc[0] + 3) ($sc[1] + 0.5) }
# label sticker with retro stripes
$stk = New-RR 14 9 292 60 8
$cg2.SetClip($stk)
Put-Fill $cg2 '#F1E7CC' 255 14 9 292 60
Put-Fill $cg2 '#E4572E' 255 14 51 292 6; Put-Fill $cg2 '#F3A712' 255 14 57 292 6; Put-Fill $cg2 '#29A19C' 255 14 63 292 6
Put-Fill $cg2 '#C9BFA4' 255 196 14 1 32
$cg2.ResetClip(); $stk.Dispose()
# reel window
Put-RR $cg2 (Get-C 255 '#0B0B11') 18 76 284 130 14
$wp = New-Object Drawing.Pen((Get-C 255 '#5A5A70'), 1.5); $wpath = New-RR 18 76 284 130 14; $cg2.DrawPath($wp, $wpath); $wp.Dispose(); $wpath.Dispose()
$ctReels = @(@{ cx = 86; t = 'CPU'; a = '#F3A712'; m = 0 }, @{ cx = 234; t = 'GPU'; a = '#29D1C8'; m = 1 })
$ctCy = 141
foreach ($rl in $ctReels) {
    Put-Dot $cg2 (Get-C 255 '#5B3A26') ($rl.cx - 63) ($ctCy - 63) 126 126
    foreach ($rr in 61, 58, 55) { $tp = New-Object Drawing.Pen((Get-C 90 '#2A1A10'), 1); $cg2.DrawEllipse($tp, ($rl.cx - $rr), ($ctCy - $rr), (2 * $rr), (2 * $rr)); $tp.Dispose() }
    Put-Dot $cg2 (Get-C 255 '#0B0B11') ($rl.cx - 53) ($ctCy - 53) 106 106
}
Put-Fill $cg2 '#5B3A26' 255 142 80 36 5
Put-Poly $cg2 (Get-C 255 '#14141B') @(120, 209, 200, 209, 194, 233, 126, 233)
Put-Dot $cg2 (Get-C 255 '#05050A') 138 216 9 9; Put-Dot $cg2 (Get-C 255 '#05050A') 173 216 9 9
$cg2.Dispose()
$ctBg = {
    param($g, $t)
    $g.DrawImageUnscaled($ctLayer.bmp, 0, 0)
    foreach ($rl in $ctReels) {
        $rot = 720 * $t
        $g.TranslateTransform([single]$rl.cx, [single]$ctCy); $g.RotateTransform([single]$rot)
        $pen = New-Object Drawing.Pen((Get-C 255 '#EDEDF2'), 2); $g.DrawEllipse($pen, -51, -51, 102, 102); $pen.Dispose()
        for ($i = 0; $i -lt 6; $i++) {
            $g.RotateTransform(60)
            Put-Fill $g '#EDEDF2' 255 -3.5 -51 7 8
        }
        $g.ResetTransform()
    }
    # tape moving across the top guide
    for ($i = 0; $i -lt 4; $i++) { Put-Fill $g '#8A5A3A' 255 (142 + (Get-Frac (4 * $t + $i / 4.0)) * 32) 81 3 3 }
    # blinking record light
    if ([Math]::Sin($TAU * 5 * $t) -gt 0) { Put-Blob $g 160 196 9 9 (Get-C 200 '#FF3B3B'); Put-Dot $g (Get-C 255 '#FF5A5A') 157.5 193.5 5 5 }
}
$ctUi = {
    param($g)
    foreach ($rl in $ctReels) {
        Put-Dot $g (Get-C 255 '#14141C') ($rl.cx - 43) ($ctCy - 43) 86 86
        $pen = New-Object Drawing.Pen((Get-C 200 $rl.a), 1.5); $g.DrawEllipse($pen, ($rl.cx - 43), ($ctCy - 43), 86, 86); $pen.Dispose()
        Put-Text $g $rl.t 'Segoe UI' 9 (Get-C 255 $rl.a) $rl.cx ($ctCy - 29)
    }
    Put-Text $g 'RAM' 'Segoe UI' 9.5 (Get-C 255 '#F3A712') 22 221 'L'
    Put-Text $g 'FAN' 'Segoe UI' 9.5 (Get-C 255 '#29D1C8') 204 221 'L'
}
$ctEl = {
    Add-Clock 104 30 27 '#1E1A2E' 250 20 11 '#B23A2E' 250 38 14 '#1E1A2E'
    foreach ($rl in $ctReels) {
        Add-S $rl.cx ($ctCy - 2) $rl.m 1 26 '#FFFFFF'
        Add-S $rl.cx ($ctCy + 27) $rl.m 2 15 $rl.a
    }
    Add-S 84 221 2 2 15 '#FFFFFF'
    Add-S 272 221 5 1 10.5 '#FFFFFF'
}
Build-Theme 'Cassette' $YH 134 $ctUi $ctEl $ctBg 0.04
