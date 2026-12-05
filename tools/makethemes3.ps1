param(
    [string]$OutDir,
    [int]$Frames = 240,
    [string]$Only = '',
    [string]$Lib = (Join-Path $PSScriptRoot 'makethemes2.ps1')
)
# Load shared helpers (Build-Theme, Put-Text, ...) without rebuilding the earlier themes.
$myOnly = $Only
. $Lib -OutDir $OutDir -Frames $Frames -Only '__none__'
$Only = $myOnly

function New-P([single]$x, [single]$y) { New-Object Drawing.PointF($x, $y) }
function Get-Frac([double]$v) { $v - [Math]::Floor($v) }
function New-Layer {
    $b = New-Object Drawing.Bitmap($W, $H, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $gr = [Drawing.Graphics]::FromImage($b)
    $gr.SmoothingMode = 'AntiAlias'; $gr.PixelOffsetMode = 'HighQuality'; $gr.TextRenderingHint = 'AntiAliasGridFit'
    $gr.Clear([Drawing.Color]::Transparent)
    @{ bmp = $b; g = $gr }
}
function Put-Fill($g, [string]$hex, [int]$al, [single]$x, [single]$y, [single]$wd, [single]$ht) {
    $b = New-Object Drawing.SolidBrush((Get-C $al $hex)); $g.FillRectangle($b, $x, $y, $wd, $ht); $b.Dispose()
}
function Put-Dot($g, $color, [single]$x, [single]$y, [single]$wd, [single]$ht) {
    $b = New-Object Drawing.SolidBrush($color); $g.FillEllipse($b, $x, $y, $wd, $ht); $b.Dispose()
}
function Put-Poly($g, $color, [single[]]$xy) {
    $pts = New-Object 'Collections.Generic.List[Drawing.PointF]'
    for ($i = 0; $i -lt $xy.Length; $i += 2) { $pts.Add((New-P $xy[$i] $xy[$i + 1])) }
    $b = New-Object Drawing.SolidBrush($color); $g.FillPolygon($b, $pts.ToArray()); $b.Dispose()
}
function Put-Ridge($g, $color, [double]$base, [double]$a1, [double]$l1, [double]$a2, [double]$l2, [double]$ph) {
    $pts = New-Object 'Collections.Generic.List[Drawing.PointF]'
    $pts.Add((New-P -2 ($H + 2)))
    for ($x = -2; $x -le $W + 2; $x += 3) { $pts.Add((New-P $x ($base + $a1 * [Math]::Sin($x / $l1 + $ph) + $a2 * [Math]::Sin($x / $l2 + 2 * $ph)))) }
    $pts.Add((New-P ($W + 2) ($H + 2)))
    $b = New-Object Drawing.SolidBrush($color); $g.FillPolygon($b, $pts.ToArray()); $b.Dispose()
}
function Put-VGrad($g, [single]$y0, [single]$y1, [string[]]$hexes, [single[]]$pos) {
    $br = New-Object Drawing.Drawing2D.LinearGradientBrush((New-P 0 ($y0 - 1)), (New-P 0 ($y1 + 1)), $white, $white)
    $cb = New-Object Drawing.Drawing2D.ColorBlend($hexes.Length)
    $cb.Colors = [Drawing.Color[]]($hexes | ForEach-Object { Get-C 255 $_ })
    $cb.Positions = $pos
    $br.InterpolationColors = $cb
    $g.FillRectangle($br, 0, $y0, $W, ($y1 - $y0)); $br.Dispose()
}

# =====================================================================
# 5. FOREST MIST (nature)
# =====================================================================
function Put-Pine($g, [single]$x, [single]$by, [single]$ht, $color) {
    for ($i = 0; $i -lt 4; $i++) {
        $top = $by - $ht + $i * $ht * 0.2
        $bot = $top + $ht * 0.42
        $half = $ht * 0.42 * (0.33 + 0.2 * $i)
        Put-Poly $g $color @($x, $top, ($x - $half), $bot, ($x + $half), $bot)
    }
}
$rndF = New-Object Random(42)
$fl0 = New-Layer
Put-VGrad $fl0.g 0 $H @('#071A28', '#184A50', '#6FA07A', '#F2C873', '#F8E2A8') ([single[]]@(0, 0.3, 0.52, 0.66, 1))
Put-Blob $fl0.g 228 140 85 85 (Get-C 230 '#FFF3C4')
Put-Ridge $fl0.g (Get-C 255 '#3B7468') 132 13 50 7 21 0.6
Put-Ridge $fl0.g (Get-C 255 '#2A5A50') 150 9 36 5 14 1.9
$fl0.g.Dispose()
$fl1 = New-Layer
$cMid = Get-C 255 '#143C31'
for ($i = 0; $i -lt 26; $i++) { Put-Pine $fl1.g ($i * 13 + $rndF.Next(-5, 6)) ($rndF.Next(182, 196)) ($rndF.Next(38, 72)) $cMid }
Put-Fill $fl1.g '#143C31' 255 0 186 $W 60
$fl1.g.Dispose()
$fl2 = New-Layer
$cNear = Get-C 255 '#06170F'
foreach ($px in 8, 34, 60, 262, 288, 314, 150) { Put-Pine $fl2.g ($px + $rndF.Next(-6, 7)) 246 ($rndF.Next(70, 140)) $cNear }
Put-Ridge $fl2.g $cNear 232 3 30 2 11 0.3
$fl2.g.Dispose()
$fogs = 1..7 | ForEach-Object { @{ x0 = $rndF.NextDouble(); y = $(if ($_ -le 4) { $rndF.Next(150, 172) } else { $rndF.Next(196, 216) }); rx = $rndF.Next(80, 130); ry = $rndF.Next(10, 18); k = $(if ($_ % 2) { 1 } else { -1 }); near = ($_ -gt 4) } }
$flies = 1..28 | ForEach-Object { @{ x = $rndF.Next(6, 314); y = $rndF.Next(70, 232); r = $rndF.Next(5, 14); k = $rndF.Next(1, 3) * $(if ($rndF.Next(2)) { 1 } else { -1 }); p = $rndF.NextDouble(); k2 = $rndF.Next(1, 5); p2 = $rndF.NextDouble() } }
function Put-Fog($g, $f, [double]$t) {
    $span = $W + 2 * $f.rx
    $x = (Get-Frac ($f.x0 + $f.k * $t)) * $span - $f.rx
    Put-Blob $g $x $f.y $f.rx $f.ry ([Drawing.Color]::FromArgb(105, 235, 255, 240))
}
$fmBg = {
    param($g, $t)
    $g.DrawImageUnscaled($fl0.bmp, 0, 0)
    foreach ($f in $fogs) { if (-not $f.near) { Put-Fog $g $f $t } }
    $g.DrawImageUnscaled($fl1.bmp, 0, 0)
    foreach ($f in $fogs) { if ($f.near) { Put-Fog $g $f $t } }
    $g.DrawImageUnscaled($fl2.bmp, 0, 0)
    foreach ($f in $flies) {
        $x = $f.x + $f.r * [Math]::Cos($TAU * ($f.k * $t + $f.p))
        $y = $f.y + $f.r * 0.6 * [Math]::Sin($TAU * (2 * $f.k * $t + $f.p))
        $al = [int](40 + 215 * [Math]::Pow(0.5 + 0.5 * [Math]::Sin($TAU * ($f.k2 * $t + $f.p2)), 2))
        Put-Dot $g ([Drawing.Color]::FromArgb([int]($al / 5), 220, 255, 120)) ($x - 3) ($y - 3) 8 8
        Put-Dot $g ([Drawing.Color]::FromArgb($al, 236, 255, 150)) $x $y 2 2
    }
}
$fmCards = @(@{ x = 6; t = 'CPU'; a = '#B6F09C'; m = 0 }, @{ x = 163; t = 'GPU'; a = '#FFD98A'; m = 1 })
$fmStones = @(
    @{ cx = 43;  t = 'RAM'; a = '#B6F09C'; e1 = @(2, 2); e2 = @(2, 4) },
    @{ cx = 121; t = 'SSD'; a = '#8FE3C8'; e1 = @(3, 1); e2 = @(3, 2) },
    @{ cx = 199; t = 'NET'; a = '#9FD8FF'; e1 = @(4, 2); e2 = @(4, 1) },
    @{ cx = 277; t = 'FAN'; a = '#FFD98A'; e1 = @(5, 1); e2 = @(5, 3) }
)
$fmUi = {
    param($g)
    $ft = [Drawing.Color]::FromArgb(120, 4, 22, 16); $fb = [Drawing.Color]::FromArgb(165, 3, 14, 10)
    $sp = New-Object Drawing.Pen([Drawing.Color]::FromArgb(60, 255, 255, 255), 1)
    foreach ($c in $fmCards) {
        $x = $c.x
        Put-Panel $g $x 68 151 82 12 $ft $fb (Get-C 120 $c.a) (Get-C 255 $c.a)
        $chip = New-RR ($x + 9) 76 34 15 7
        $cbr = New-Object Drawing.SolidBrush((Get-C 235 $c.a)); $g.FillPath($cbr, $chip); $cbr.Dispose(); $chip.Dispose()
        Put-Text $g $c.t 'Segoe UI' 8 ([Drawing.Color]::FromArgb(255, 4, 24, 16)) ($x + 26) 83.5
        $g.DrawLine($sp, ($x + 88), 78, ($x + 88), 140)
        $g.DrawLine($sp, ($x + 96), 97.5, ($x + 142), 97.5); $g.DrawLine($sp, ($x + 96), 121.5, ($x + 142), 121.5)
    }
    $sp.Dispose()
    foreach ($s in $fmStones) {
        $path = New-Object Drawing.Drawing2D.GraphicsPath
        $path.AddEllipse(($s.cx - 37), 157, 74, 78)
        $fill = New-Object Drawing.Drawing2D.LinearGradientBrush((New-P 0 156), (New-P 0 236), $ft, $fb)
        $g.FillPath($fill, $path); $fill.Dispose()
        $pen = New-Object Drawing.Pen((Get-C 130 $s.a), 1.2); $g.DrawPath($pen, $path); $pen.Dispose(); $path.Dispose()
        Put-Text $g $s.t 'Segoe UI' 7.5 (Get-C 255 $s.a) $s.cx 172
    }
}
$fmEl = {
    Add-Clock 160 24 26 '#FFFFFF' 116 53 10 '#D8F7C2' 214 53 11 '#FFFFFF'
    foreach ($c in $fmCards) {
        $x = $c.x; $m = $c.m
        Add-S ($x + 46) 118 $m 1 21 '#FFFFFF'
        Add-S ($x + 119) 86 $m 2 10.5 '#FFFFFF'
        Add-S ($x + 119) 110 $m 4 10.5 $c.a
        Add-S ($x + 119) 133 $m 3 8.5 '#E4F5E0'
    }
    foreach ($s in $fmStones) {
        Add-S $s.cx 193 $s.e1[0] $s.e1[1] 10 '#FFFFFF'
        Add-S $s.cx 214 $s.e2[0] $s.e2[1] 8 '#E4F5E0'
    }
}
Build-Theme 'ForestMist' $YH 134 $fmUi $fmEl $fmBg 0.18

# =====================================================================
# 6. SAKURA LAKE (nature)
# =====================================================================
$rndK = New-Object Random(77)
$sk0 = New-Layer
$sg = $sk0.g
Put-VGrad $sg 0 152 @('#1C1440', '#5E3A84', '#D97FA8', '#FFD2B0') ([single[]]@(0, 0.42, 0.8, 1))
Put-Blob $sg 104 146 95 80 (Get-C 215 '#FFE8CC')
Put-Ridge $sg (Get-C 255 '#6A4A92') 140 5 30 3 11 1.2
Put-Poly $sg (Get-C 255 '#453470') @(8, 152, 58, 106, 88, 70, 97, 61, 113, 61, 123, 72, 152, 108, 204, 152)
Put-Poly $sg (Get-C 245 '#FBEFF6') @(88, 70, 97, 61, 113, 61, 123, 72, 117, 81, 110, 73, 104, 84, 97, 74, 92, 80)
Put-VGrad $sg 152 $H @('#7A4C8E', '#3A2460', '#150E2E') ([single[]]@(0, 0.35, 1))
Put-Poly $sg (Get-C 70 '#2A1C50') @(8, 152, 58, 190, 88, 220, 97, 228, 113, 228, 123, 219, 152, 188, 204, 152)
Put-Blob $sg 104 160 120 16 (Get-C 120 '#FFD9C0')
# blossom branch from the top-left corner
$bp = New-Object Drawing.Pen((Get-C 255 '#1B0F22'), 4); $bp.StartCap = 'Round'; $bp.EndCap = 'Round'
$sg.DrawBezier($bp, -6, 6, 40, 14, 80, 40, 150, 30); $bp.Width = 2.4
$sg.DrawBezier($bp, 50, 20, 70, 44, 84, 52, 104, 66)
$sg.DrawBezier($bp, 96, 35, 120, 20, 140, 14, 168, 16); $bp.Width = 1.4
$sg.DrawBezier($bp, 20, 9, 30, 30, 34, 42, 30, 58); $bp.Dispose()
$anchors = @(@(20, 10), @(42, 16), @(64, 26), @(88, 34), @(112, 34), @(140, 30), @(150, 30), @(70, 42), @(88, 54), @(104, 66), @(122, 22), @(146, 15), @(168, 16), @(30, 34), @(31, 56))
foreach ($a in $anchors) {
    for ($i = 0; $i -lt 5; $i++) {
        $bx = $a[0] + $rndK.Next(-8, 9); $by = $a[1] + $rndK.Next(-7, 8); $bs = $rndK.Next(4, 8)
        $hex = @('#FFB7D5', '#FF9CC8', '#FFD3E6', '#FFFFFF')[$rndK.Next(0, 4)]
        Put-Dot $sg (Get-C 235 $hex) ($bx - $bs / 2) ($by - $bs / 2) $bs $bs
    }
}
$sg.Dispose()
$petals = 1..40 | ForEach-Object { @{ x = $rndK.Next(0, $W); p = $rndK.NextDouble(); k = $rndK.Next(1, 3); sw = 6 + $rndK.NextDouble() * 14; k2 = $rndK.Next(1, 4); p2 = $rndK.NextDouble(); k3 = $rndK.Next(1, 4); s = 3.5 + $rndK.NextDouble() * 3; hex = @('#FFB7D5', '#FFD3E6', '#FF9CC8', '#FFF0F6')[$rndK.Next(0, 4)] } }
$shim = 1..16 | ForEach-Object { @{ x = $rndK.Next(4, 190); y = $rndK.Next(160, 236); len = $rndK.Next(8, 24); k = $rndK.Next(1, 4); p = $rndK.NextDouble() } }
$skBg = {
    param($g, $t)
    $g.DrawImageUnscaled($sk0.bmp, 0, 0)
    foreach ($s in $shim) {
        $al = [int](90 * (0.5 + 0.5 * [Math]::Sin($TAU * ($s.k * $t + $s.p))))
        $pen = New-Object Drawing.Pen([Drawing.Color]::FromArgb($al, 255, 225, 235), 1)
        $g.DrawLine($pen, [single]$s.x, [single]$s.y, [single]($s.x + $s.len), [single]$s.y); $pen.Dispose()
    }
    foreach ($p in $petals) {
        $pr = Get-Frac ($p.k * $t + $p.p)
        $y = -8 + $pr * ($H + 16)
        $x = ((Get-Frac (($p.x + 70 * $pr + $p.sw * [Math]::Sin($TAU * ($p.k2 * $t + $p.p2))) / $W)) * $W)
        $g.TranslateTransform([single]$x, [single]$y)
        $g.RotateTransform([single](360 * ($p.k3 * $t + $p.p2)))
        Put-Dot $g (Get-C 235 $p.hex) (-$p.s / 2) (-$p.s / 3.4) $p.s ($p.s / 1.7)
        $g.ResetTransform()
    }
}
$skRows = @(@('RAM', '#FFD3E6'), @('SSD', '#C9B6FF'), @('DL', '#9FD8FF'), @('UL', '#9FD8FF'), @('FAN', '#FFD98A'), @('PUMP', '#FFD98A'))
$skUi = {
    param($g)
    Put-Panel $g 198 6 116 228 11 ([Drawing.Color]::FromArgb(140, 30, 16, 50)) ([Drawing.Color]::FromArgb(185, 16, 8, 30)) (Get-C 140 '#FFB7D5') (Get-C 255 '#FFB7D5')
    $sp = New-Object Drawing.Pen([Drawing.Color]::FromArgb(70, 255, 255, 255), 1)
    $i = 0
    foreach ($c in @(@('CPU', '#FFB7D5'), @('GPU', '#C9B6FF'))) {
        $y = 20 + 50 * $i; $i++
        $chip = New-RR 206 ($y - 7.5) 32 15 7
        $cbr = New-Object Drawing.SolidBrush((Get-C 235 $c[1])); $g.FillPath($cbr, $chip); $cbr.Dispose(); $chip.Dispose()
        Put-Text $g $c[0] 'Segoe UI' 8 ([Drawing.Color]::FromArgb(255, 28, 14, 46)) 222 $y
        $g.DrawLine($sp, 208, ($y + 36.5), 304, ($y + 36.5))
    }
    for ($r = 0; $r -lt 6; $r++) {
        Put-Text $g $skRows[$r][0] 'Segoe UI' 7.5 (Get-C 255 $skRows[$r][1]) 207 (121 + 21 * $r) 'L'
    }
    $sp.Dispose()
}
$skEl = {
    Add-Clock 100 186 30 '#FFFFFF' 60 217 11 '#FFD3E6' 148 217 12 '#FFFFFF'
    foreach ($m in 0, 1) {
        $y = 20 + 50 * $m
        Add-S 276 $y $m 1 15 '#FFFFFF'
        Add-S 228 ($y + 22) $m 2 10 '#FFFFFF'
        Add-S 284 ($y + 22) $m 4 10 '#FFD3E6'
    }
    Add-S 250 121 2 2 9.5 '#FFFFFF'; Add-S 290 121 2 4 8 '#EADCF5'
    Add-S 250 142 3 1 9.5 '#FFFFFF'; Add-S 291 142 3 2 9 '#EADCF5'
    Add-S 272 163 4 2 9.5 '#FFFFFF'
    Add-S 272 184 4 1 9.5 '#FFFFFF'
    Add-S 274 205 5 1 9.5 '#FFFFFF'
    Add-S 274 226 5 3 9.5 '#FFFFFF'
}
Build-Theme 'SakuraLake' $YH 134 $skUi $skEl $skBg 0.2

# =====================================================================
# 7. NEOFETCH TERMINAL (linux, Tokyo Night colours)
# =====================================================================
$nfCmds = 'sensors', 'htop', 'free -h'
$nfFont = New-Object Drawing.Font('Consolas', 8.5, [Drawing.FontStyle]::Bold, [Drawing.GraphicsUnit]::Point)
$nfGreen = New-Object Drawing.SolidBrush((Get-C 255 '#9ECE6A'))
$nfFg = New-Object Drawing.SolidBrush((Get-C 255 '#C0CAF5'))
$nfBg = {
    param($g, $t)
    $g.Clear((Get-C 255 '#1A1B26'))
    # penguin
    $cx = 50; $body = Get-C 255 '#3B4261'; $or = Get-C 255 '#FF9E64'
    Put-Dot $g $or ($cx - 27) 129 25 11; Put-Dot $g $or ($cx + 2) 129 25 11
    Put-Dot $g $body ($cx - 41) 74 15 46; Put-Dot $g $body ($cx + 26) 74 15 46
    Put-Dot $g $body ($cx - 32) 58 64 79
    Put-Dot $g $body ($cx - 22) 30 44 46
    Put-Dot $g (Get-C 255 '#E6E9F5') ($cx - 22) 72 44 61
    $blink = ((Get-Frac ($t * 3)) -gt 0.94)
    if ($blink) {
        $pen = New-Object Drawing.Pen((Get-C 255 '#E6E9F5'), 2)
        $g.DrawLine($pen, ($cx - 13), 50, ($cx - 3), 50); $g.DrawLine($pen, ($cx + 3), 50, ($cx + 13), 50); $pen.Dispose()
    } else {
        Put-Dot $g $white ($cx - 14) 42 12 15; Put-Dot $g $white ($cx + 2) 42 12 15
        $look = 1.5 * [Math]::Sin($TAU * $t)
        Put-Dot $g (Get-C 255 '#16161E') ($cx - 9 + $look) 48 5 6; Put-Dot $g (Get-C 255 '#16161E') ($cx + 5 + $look) 48 5 6
    }
    Put-Poly $g (Get-C 255 '#E0AF68') @(($cx - 9), 60, ($cx + 9), 60, $cx, 70)
    # typed prompt
    $seg = [Math]::Min(2, [int][Math]::Floor($t * 3)); $u = $t * 3 - $seg
    $cmd = $nfCmds[$seg]
    $n = if ($u -lt 0.45) { [int][Math]::Floor($u / 0.45 * $cmd.Length) } elseif ($u -lt 0.92) { $cmd.Length } else { 0 }
    $g.DrawString('$', $nfFont, $nfGreen, 8, 196, $sfL)
    if ($n -gt 0) { $g.DrawString($cmd.Substring(0, $n), $nfFont, $nfFg, 20, 196, $sfL) }
    if (([int][Math]::Floor($t * 20)) % 2 -eq 0) { Put-Fill $g '#C0CAF5' 255 (22.5 + 6.25 * $n) 190 6 12 }
}
$nfKeys = @(@('CPU', '#F7768E'), @('CLK', '#F7768E'), @('GPU', '#BB9AF7'), @('CLK', '#BB9AF7'), @('MEM', '#E0AF68'), @('NET', '#7DCFFF'), @('FAN', '#9ECE6A'))
$nfUi = {
    param($g)
    Put-Fill $g '#24283B' 255 0 0 $W 19
    $i = 0; foreach ($hex in '#F7768E', '#E0AF68', '#9ECE6A') { Put-Dot $g (Get-C 255 $hex) (7 + 12 * $i) 5 8 8; $i++ }
    Put-Text $g 'tux@linux: ~' 'Consolas' 8 (Get-C 255 '#A9B1D6') 160 10
    Put-Text $g 'tux' 'Consolas' 9.5 (Get-C 255 '#7AA2F7') 104 33 'L'
    Put-Text $g '@' 'Consolas' 9.5 (Get-C 255 '#C0CAF5') 126 33 'L'
    Put-Text $g 'linux' 'Consolas' 9.5 (Get-C 255 '#7AA2F7') 135 33 'L'
    $pen = New-Object Drawing.Pen((Get-C 255 '#565F89'), 1); $pen.DashStyle = 'Dash'
    $g.DrawLine($pen, 105, 43.5, 310, 43.5); $pen.Dispose()
    for ($r = 0; $r -lt 7; $r++) { Put-Text $g $nfKeys[$r][0] 'Consolas' 9.5 (Get-C 255 $nfKeys[$r][1]) 104 (58 + 23 * $r) 'L' }
    $dark = '#414868', '#F7768E', '#9ECE6A', '#E0AF68', '#7AA2F7', '#BB9AF7', '#7DCFFF', '#A9B1D6'
    $lite = '#565F89', '#FF899D', '#B9F27C', '#FF9E64', '#8DB0FF', '#C7A9FF', '#A4DAFF', '#C0CAF5'
    for ($i = 0; $i -lt 8; $i++) { Put-Fill $g $dark[$i] 255 (10 + 10 * $i) 152 10 11; Put-Fill $g $lite[$i] 255 (10 + 10 * $i) 163 10 11 }
    # tmux status bar
    Put-Fill $g '#9ECE6A' 255 0 222 $W 18
    Put-Text $g '[0] 0:zsh*' 'Consolas' 8.5 (Get-C 255 '#1A1B26') 5 231.5 'L'
}
$nfEl = {
    Add-Clock 296 231 9 '#1A1B26' 186 231 8.5 '#1A1B26' 250 231 9 '#1A1B26'
    $map = @(@(0, 1, 0, 2), @(0, 3, 0, 4), @(1, 1, 1, 2), @(1, 3, 1, 4), @(2, 2, 2, 4), @(4, 2, 4, 1), @(5, 1, 5, 3))
    for ($r = 0; $r -lt 7; $r++) {
        $y = 58 + 23 * $r; $e = $map[$r]
        Add-S 186 $y $e[0] $e[1] 10 '#C0CAF5'
        Add-S 268 $y $e[2] $e[3] 10 '#C0CAF5'
    }
}
Build-Theme 'NeofetchTerm' 'Consolas' 0 $nfUi $nfEl $nfBg 0.13

# =====================================================================
# 8. TILING WM (linux, Nord colours, pipes.sh tile)
# =====================================================================
$rndP = New-Object Random(9)
$pCols = 23; $pRows = 13; $pX = 170; $pY = 148; $pCell = 6
$pHex = '#88C0D0', '#A3BE8C', '#EBCB8B', '#BF616A', '#B48EAD'
$pState = 0..4 | ForEach-Object { @{ c = $rndP.Next(0, $pCols); r = $rndP.Next(0, $pRows); d = $rndP.Next(0, 4) } }
$pSegs = New-Object Collections.ArrayList
$dxs = 1, 0, -1, 0; $dys = 0, 1, 0, -1
for ($step = 0; $step -lt 64; $step++) {
    for ($i = 0; $i -lt 5; $i++) {
        $s = $pState[$i]
        $roll = $rndP.NextDouble()
        if ($roll -lt 0.14) { $s.d = ($s.d + 1) % 4 } elseif ($roll -lt 0.28) { $s.d = ($s.d + 3) % 4 }
        $nc = $s.c + $dxs[$s.d]; $nr = $s.r + $dys[$s.d]
        if ($nc -lt 0 -or $nc -ge $pCols -or $nr -lt 0 -or $nr -ge $pRows) {
            $s.c = ($nc + $pCols) % $pCols; $s.r = ($nr + $pRows) % $pRows
        } else {
            [void]$pSegs.Add(@{ i = $i; x1 = $pX + $s.c * $pCell; y1 = $pY + $s.r * $pCell; x2 = $pX + $nc * $pCell; y2 = $pY + $nr * $pCell })
            $s.c = $nc; $s.r = $nr
        }
    }
}
$pPens = $pHex | ForEach-Object { $pn = New-Object Drawing.Pen((Get-C 255 $_), 2); $pn.StartCap = 'Round'; $pn.EndCap = 'Round'; $pn }
$twBlobs = @(
    @{ hex = '#88C0D0'; kx = 1; ky = 1; px = 0.0; py = 0.25 },
    @{ hex = '#B48EAD'; kx = 1; ky = 2; px = 0.5; py = 0.6 },
    @{ hex = '#A3BE8C'; kx = 2; ky = 1; px = 0.3; py = 0.1 }
)
$twBg = {
    param($g, $t)
    $g.Clear((Get-C 255 '#232831'))
    foreach ($b in $twBlobs) {
        Put-Blob $g (160 + 130 * [Math]::Cos($TAU * ($b.kx * $t + $b.px))) (125 + 90 * [Math]::Sin($TAU * ($b.ky * $t + $b.py))) 120 120 (Get-C 190 $b.hex)
    }
    Put-Fill $g '#242933' 255 164 135 149 98
    $n = [int]([Math]::Min(1.0, $t / 0.9) * $pSegs.Count)
    for ($k = 0; $k -lt $n; $k++) { $s = $pSegs[$k]; $g.DrawLine($pPens[$s.i], [single]$s.x1, [single]$s.y1, [single]$s.x2, [single]$s.y2) }
}
$twTiles = @(
    @{ x = 6;   y = 26;  ht = 102; t = 'cpu';      focus = $true;  fill = $true },
    @{ x = 163; y = 26;  ht = 102; t = 'gpu';      focus = $false; fill = $true },
    @{ x = 6;   y = 134; ht = 100; t = 'sys';      focus = $false; fill = $true },
    @{ x = 163; y = 134; ht = 100; t = 'pipes.sh'; focus = $false; fill = $false }
)
$twSys = @(@('MEM', '#EBCB8B'), @('DSK', '#D08770'), @('NET', '#88C0D0'), @('FAN', '#A3BE8C'))
$twUi = {
    param($g)
    Put-Fill $g '#2E3440' 250 0 0 $W 20
    Put-Fill $g '#88C0D0' 255 0 19 $W 1
    for ($i = 0; $i -lt 4; $i++) {
        if ($i -eq 0) { Put-Fill $g '#88C0D0' 255 4 3 15 14 }
        $col = if ($i -eq 0) { '#2E3440' } else { '#D8DEE9' }
        Put-Text $g ([string]($i + 1)) 'Consolas' 8.5 (Get-C 255 $col) (11.5 + 17 * $i) 10
    }
    foreach ($tile in $twTiles) {
        $x = $tile.x; $y = $tile.y
        if ($tile.fill) { Put-Fill $g '#2E3440' 222 $x $y 151 $tile.ht }
        $bc = if ($tile.focus) { '#88C0D0' } else { '#4C566A' }
        $pen = New-Object Drawing.Pen((Get-C 255 $bc), 2)
        $g.DrawRectangle($pen, ($x + 1), ($y + 1), 149, ($tile.ht - 2)); $pen.Dispose()
        if (-not $tile.fill) { Put-Fill $g '#242933' 255 ($x + 4) ($y + 4) 60 11 }
        Put-Text $g $tile.t 'Consolas' 7 (Get-C 255 '#81A1C1') ($x + 7) ($y + 10) 'L'
    }
    $dim = Get-C 255 '#8F9BB3'
    foreach ($x in 6, 163) {
        Put-Fill $g '#4C566A' 255 ($x + 10) 89 131 1
        Put-Text $g 'load' 'Consolas' 6.5 $dim ($x + 27) 98
        Put-Text $g 'clk' 'Consolas' 6.5 $dim ($x + 76) 98
        Put-Text $g 'pwr' 'Consolas' 6.5 $dim ($x + 125) 98
    }
    for ($r = 0; $r -lt 4; $r++) { Put-Text $g $twSys[$r][0] 'Consolas' 8.5 (Get-C 255 $twSys[$r][1]) 14 (161 + 20 * $r) 'L' }
}
$twEl = {
    Add-Clock 294 10 10 '#ECEFF4' 150 10 9 '#88C0D0' 222 10 9 '#EBCB8B'
    foreach ($m in 0, 1) {
        $x = 6 + 157 * $m
        Add-S ($x + 78) 63 $m 1 23 '#ECEFF4'
        Add-S ($x + 27) 113 $m 2 10 '#ECEFF4'
        Add-S ($x + 76) 113 $m 3 9 '#88C0D0'
        Add-S ($x + 125) 113 $m 4 10 '#EBCB8B'
    }
    $map = @(@(2, 2, 2, 4), @(3, 1, 3, 2), @(4, 2, 4, 1), @(5, 1, 5, 3))
    for ($r = 0; $r -lt 4; $r++) {
        $y = 161 + 20 * $r; $e = $map[$r]
        Add-S 69 $y $e[0] $e[1] 8.5 '#ECEFF4'
        Add-S 127 $y $e[2] $e[3] 8.5 '#D8DEE9'
    }
}
Build-Theme 'TilingWM' 'Consolas' 0 $twUi $twEl $twBg 0.8
