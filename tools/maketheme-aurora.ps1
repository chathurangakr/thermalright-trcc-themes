param(
    [string]$OutTr,
    [string]$OutPreview,
    [int]$Frames = 240
)
Add-Type -AssemblyName System.Drawing
$W = 320; $H = 240

function New-Color([int]$a, [string]$hex) {
    $c = [Drawing.ColorTranslator]::FromHtml($hex)
    [Drawing.Color]::FromArgb($a, $c.R, $c.G, $c.B)
}
function New-RoundRect([single]$x, [single]$y, [single]$w, [single]$h, [single]$r) {
    $p = New-Object Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $p.AddArc($x, $y, $d, $d, 180, 90)
    $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $p.CloseFigure()
    $p
}
$sfC = New-Object Drawing.StringFormat
$sfC.Alignment = 'Center'; $sfC.LineAlignment = 'Center'
$sfC.FormatFlags = 'NoWrap,NoClip'
$sfL = New-Object Drawing.StringFormat
$sfL.Alignment = 'Near'; $sfL.LineAlignment = 'Center'
$sfL.FormatFlags = 'NoWrap,NoClip'

function Draw-Text($g, [string]$s, [string]$font, [single]$pt, [bool]$bold, $color, [single]$x, [single]$y, $sf) {
    $style = if ($bold) { [Drawing.FontStyle]::Bold } else { [Drawing.FontStyle]::Regular }
    $f = New-Object Drawing.Font($font, $pt, $style, [Drawing.GraphicsUnit]::Point)
    $b = New-Object Drawing.SolidBrush($color)
    $g.DrawString($s, $f, $b, $x, $y, $sf)
    $b.Dispose(); $f.Dispose()
}
function Draw-Panel($g, [single]$x, [single]$y, [single]$w, [single]$h, [string]$accent, [single]$r) {
    $path = New-RoundRect $x $y $w $h $r
    $fill = New-Object Drawing.Drawing2D.LinearGradientBrush(
        (New-Object Drawing.PointF($x, $y)), (New-Object Drawing.PointF($x, ($y + $h))),
        [Drawing.Color]::FromArgb(118, 10, 14, 34), [Drawing.Color]::FromArgb(160, 5, 7, 20))
    $g.FillPath($fill, $path)
    $pen = New-Object Drawing.Pen((New-Color 120 $accent), 1)
    $g.DrawPath($pen, $path)
    # accent glow line along the top edge
    $glow = New-Object Drawing.Drawing2D.LinearGradientBrush(
        (New-Object Drawing.PointF(($x + $r), $y)), (New-Object Drawing.PointF(($x + $w - $r), $y)),
        (New-Color 255 $accent), (New-Color 0 $accent))
    $g.FillRectangle($glow, ($x + $r), $y, ($w - 2 * $r), 2)
    $glow.Dispose(); $pen.Dispose(); $fill.Dispose(); $path.Dispose()
}

# ---------------- layout ----------------
$cCPU = '#35D6FF'; $cGPU = '#C58BFF'
$dim = New-Color 255 '#93A4CC'
$cards = @(
    @{ x = 6;   title = 'CPU'; accent = $cCPU; main = 0 },
    @{ x = 163; title = 'GPU'; accent = $cGPU; main = 1 }
)
$tiles = @(
    @{ x = 6;   title = 'RAM'; accent = '#FFC857'; l1 = 'USED'; l2 = 'FREE';   e1 = @(2, 2); e2 = @(2, 4); pt2 = 10 },
    @{ x = 85;  title = 'SSD'; accent = '#5DFFA0'; l1 = 'TEMP'; l2 = 'ACTIVE'; e1 = @(3, 1); e2 = @(3, 2); pt2 = 10 },
    @{ x = 164; title = 'NET'; accent = '#5AA9FF'; l1 = 'DOWN'; l2 = 'UP';     e1 = @(4, 2); e2 = @(4, 1); pt2 = 9 },
    @{ x = 243; title = 'FAN'; accent = '#FF7AB6'; l1 = 'CPU';  l2 = 'PUMP';   e1 = @(5, 1); e2 = @(5, 3); pt2 = 9 }
)
$cardY = 44; $cardW = 151; $cardH = 102
$tileY = 150; $tileW = 71; $tileH = 86

# ---------------- static UI layer ----------------
$ui = New-Object Drawing.Bitmap($W, $H, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [Drawing.Graphics]::FromImage($ui)
$g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'; $g.PixelOffsetMode = 'HighQuality'
$g.Clear([Drawing.Color]::Transparent)

Draw-Panel $g 6 4 308 34 '#FFFFFF' 9
# header separators
$sepPen = New-Object Drawing.Pen([Drawing.Color]::FromArgb(70, 255, 255, 255), 1)
$g.DrawLine($sepPen, 104, 11, 104, 31); $g.DrawLine($sepPen, 228, 11, 228, 31)

foreach ($c in $cards) {
    $x = $c.x
    Draw-Panel $g $x $cardY $cardW $cardH $c.accent 10
    # title chip
    $chip = New-RoundRect ($x + 8) ($cardY + 7) 34 15 4
    $cb = New-Object Drawing.SolidBrush((New-Color 235 $c.accent))
    $g.FillPath($cb, $chip); $cb.Dispose(); $chip.Dispose()
    Draw-Text $g $c.title 'Segoe UI' 8 $true ([Drawing.Color]::FromArgb(255, 6, 10, 26)) ($x + 25) ($cardY + 14.5) $sfC
    # divider
    $dv = New-Object Drawing.Drawing2D.LinearGradientBrush(
        (New-Object Drawing.PointF(($x + 10), 0)), (New-Object Drawing.PointF(($x + $cardW - 10), 0)),
        (New-Color 0 $c.accent), (New-Color 0 $c.accent))
    $cbl = New-Object Drawing.Drawing2D.ColorBlend(3)
    $cbl.Colors = @((New-Color 0 $c.accent), (New-Color 170 $c.accent), (New-Color 0 $c.accent))
    $cbl.Positions = @([single]0, [single]0.5, [single]1)
    $dv.InterpolationColors = $cbl
    $g.FillRectangle($dv, ($x + 10), ($cardY + 60), ($cardW - 20), 1); $dv.Dispose()
    $g.DrawLine($sepPen, ($x + 75), ($cardY + 67), ($x + 75), ($cardY + 95))
    Draw-Text $g 'LOAD'  'Segoe UI' 6.5 $true $dim ($x + 38)  ($cardY + 69) $sfC
    Draw-Text $g 'POWER' 'Segoe UI' 6.5 $true $dim ($x + 113) ($cardY + 69) $sfC
}
foreach ($t in $tiles) {
    $x = $t.x
    Draw-Panel $g $x $tileY $tileW $tileH $t.accent 9
    Draw-Text $g $t.title 'Segoe UI' 8 $true (New-Color 255 $t.accent) ($x + $tileW / 2) ($tileY + 11) $sfC
    Draw-Text $g $t.l1 'Segoe UI' 6 $true $dim ($x + $tileW / 2) ($tileY + 24) $sfC
    $g.DrawLine($sepPen, ($x + 12), ($tileY + 47), ($x + $tileW - 12), ($tileY + 47))
    Draw-Text $g $t.l2 'Segoe UI' 6 $true $dim ($x + $tileW / 2) ($tileY + 55) $sfC
}
$sepPen.Dispose(); $g.Dispose()

# ---------------- dynamic elements (centre-anchored) ----------------
$font = 'Microsoft YaHei'
$els = New-Object Collections.ArrayList
function Add-El([int]$mode, [int]$sub, [int]$x, [int]$y, [int]$main, [int]$subc, [single]$pt, [string]$hex, [string]$text, [string]$demo) {
    [void]$els.Add(@{ mode = $mode; sub = $sub; x = $x; y = $y; main = $main; subc = $subc; pt = $pt; hex = $hex; text = $text; demo = $demo })
}
Add-El 1 2 55 21 0 0 20 '#FFFFFF' '18:04' '18:04'
Add-El 2 0 166 21 0 0 11 '#9FE8FF' 'Saturday' 'Saturday'
Add-El 3 3 271 21 0 0 14 '#FFFFFF' '12/05' '12/05'
$demoCard = @(@('5050MHz', ('57'+[char]0x2103), '28%', '65W'), @('2100MHz', ('62'+[char]0x2103), '45%', '180W'))
$i = 0
foreach ($c in $cards) {
    $x = $c.x; $m = $c.main; $d = $demoCard[$i]; $i++
    $tint = if ($m -eq 0) { '#B9F0FF' } else { '#E6CCFF' }
    Add-El 0 1 ($x + 108) ($cardY + 14) $m 3 9 $tint '' $d[0]
    Add-El 0 1 ($x + 75) ($cardY + 39) $m 1 24 '#FFFFFF' '' $d[1]
    Add-El 0 1 ($x + 38) ($cardY + 85) $m 2 13 '#FFFFFF' '' $d[2]
    Add-El 0 1 ($x + 113) ($cardY + 85) $m 4 13 $tint '' $d[3]
}
$demoTile = @(@('43%', '18.2GB'), @(('41'+[char]0x2103), '3%'), @('2.4MB/s', '310KB/s'), @('1250RPM', '2800RPM'))
$i = 0
foreach ($t in $tiles) {
    $cx = [int]($t.x + $tileW / 2); $d = $demoTile[$i]; $i++
    $pt1 = if ($t.title -eq 'NET') { 9.5 } elseif ($t.title -eq 'FAN') { 9 } else { 11 }
    Add-El 0 1 $cx ($tileY + 37) $t.e1[0] $t.e1[1] $pt1 '#FFFFFF' '' $d[0]
    Add-El 0 1 $cx ($tileY + 69) $t.e2[0] $t.e2[1] $t.pt2 '#FFFFFF' '' $d[1]
}

# ---------------- animated background ----------------
$blobs = @(
    @{ hex = '#00B7FF'; r = 150; ax = 120; ay = 70; kx = 1; ky = 1; px = 0.00; py = 0.25; a = 150 },
    @{ hex = '#7A2BFF'; r = 170; ax = 130; ay = 80; kx = 1; ky = 2; px = 0.50; py = 0.10; a = 160 },
    @{ hex = '#FF2E93'; r = 130; ax = 140; ay = 90; kx = 2; ky = 1; px = 0.30; py = 0.60; a = 120 },
    @{ hex = '#00FFC8'; r = 110; ax = 150; ay = 100; kx = 1; ky = 1; px = 0.75; py = 0.80; a = 95 }
)
$rnd = New-Object Random(7)
$stars = 1..46 | ForEach-Object {
    @{ x = $rnd.Next(0, $W); y = $rnd.Next(0, $H); s = 1 + $rnd.NextDouble() * 1.4; k = $rnd.Next(1, 4); p = $rnd.NextDouble(); dx = $rnd.Next(0, 2) }
}
function Render-Frame([double]$t) {
    $bmp = New-Object Drawing.Bitmap($W, $H, [Drawing.Imaging.PixelFormat]::Format24bppRgb)
    $g = [Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'
    $base = New-Object Drawing.Drawing2D.LinearGradientBrush(
        (New-Object Drawing.Point(0, 0)), (New-Object Drawing.Point($W, $H)),
        [Drawing.Color]::FromArgb(255, 5, 8, 24), [Drawing.Color]::FromArgb(255, 20, 8, 44))
    $g.FillRectangle($base, 0, 0, $W, $H); $base.Dispose()
    $tau = 2 * [Math]::PI
    foreach ($b in $blobs) {
        $cx = 160 + $b.ax * [Math]::Cos($tau * ($b.kx * $t + $b.px))
        $cy = 120 + $b.ay * [Math]::Sin($tau * ($b.ky * $t + $b.py))
        $r = $b.r * (1 + 0.12 * [Math]::Sin($tau * ($t + $b.px)))
        $path = New-Object Drawing.Drawing2D.GraphicsPath
        $path.AddEllipse([single]($cx - $r), [single]($cy - $r), [single](2 * $r), [single](2 * $r))
        $pg = New-Object Drawing.Drawing2D.PathGradientBrush($path)
        $pg.CenterColor = New-Color $b.a $b.hex
        $pg.SurroundColors = @((New-Color 0 $b.hex))
        $pg.SetSigmaBellShape(1.0, 1.0)
        $g.FillPath($pg, $path); $pg.Dispose(); $path.Dispose()
    }
    foreach ($s in $stars) {
        $al = [int](70 + 110 * (0.5 + 0.5 * [Math]::Sin($tau * ($s.k * $t + $s.p))))
        $sx = ($s.x + $s.dx * $W * $t) % $W
        $sb = New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb($al, 255, 255, 255))
        $g.FillEllipse($sb, [single]$sx, [single]$s.y, [single]$s.s, [single]$s.s); $sb.Dispose()
    }
    $g.DrawImageUnscaled($ui, 0, 0)
    $g.Dispose()
    $bmp
}
$jpg = [Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$ep = New-Object Drawing.Imaging.EncoderParameters(1)
$ep.Param[0] = New-Object Drawing.Imaging.EncoderParameter([Drawing.Imaging.Encoder]::Quality, [long]90)

# ---------------- preview ----------------
$pv = Render-Frame 0.12
$pv32 = New-Object Drawing.Bitmap($W, $H, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [Drawing.Graphics]::FromImage($pv32)
$g.DrawImageUnscaled($pv, 0, 0)
$g.TextRenderingHint = 'AntiAliasGridFit'
foreach ($e in $els) { Draw-Text $g $e.demo $font $e.pt $true (New-Color 255 $e.hex) $e.x $e.y $sfC }
$g.Dispose()
$pv32.Save($OutPreview, [Drawing.Imaging.ImageFormat]::Png)
$big = New-Object Drawing.Bitmap(($W * 3), ($H * 3))
$g = [Drawing.Graphics]::FromImage($big); $g.InterpolationMode = 'NearestNeighbor'; $g.PixelOffsetMode = 'Half'
$g.DrawImage($pv32, 0, 0, ($W * 3), ($H * 3)); $g.Dispose()
$big.Save(($OutPreview -replace '\.png$', '_3x.png'), [Drawing.Imaging.ImageFormat]::Png)
$big.Dispose(); $pv.Dispose(); $pv32.Dispose()

# ---------------- write .tr ----------------
$fs = [IO.File]::Create($OutTr)
$bw = New-Object IO.BinaryWriter($fs, (New-Object Text.UTF8Encoding($false)))
$bw.Write([byte[]](0xDD, 0xDC, 0xDD, 0xDC))
$bw.Write([bool]$true)
$bw.Write([int]$els.Count)
foreach ($e in $els) {
    $c = [Drawing.ColorTranslator]::FromHtml($e.hex)
    $bw.Write([int]$e.mode); $bw.Write([int]$e.sub); $bw.Write([int]$e.x); $bw.Write([int]$e.y)
    $bw.Write([int]$e.main); $bw.Write([int]$e.subc)
    $bw.Write([string]$font); $bw.Write([single]$e.pt)
    $bw.Write([byte]1); $bw.Write([byte]3); $bw.Write([byte]134)
    $bw.Write([byte]255); $bw.Write([byte]$c.R); $bw.Write([byte]$c.G); $bw.Write([byte]$c.B)
    $bw.Write([string]$e.text)
}
$bw.Write([bool]$true); $bw.Write([bool]$false)
$bw.Write([int]0); $bw.Write([int]1); $bw.Write([int]0)
$bw.Write([bool]$true)
$bw.Write([int]0); $bw.Write([int]0); $bw.Write([int]240); $bw.Write([int]320)
$bw.Write([bool]$false)
$bw.Write([int]160); $bw.Write([int]120)
$pad = New-Object byte[] 10240
for ($k = 0; $k -lt $pad.Length; $k++) { $pad[$k] = 0xDC }
$bw.Write($pad)
# mask slot: fully transparent 320x240 PNG (mask display is off)
$mask = New-Object Drawing.Bitmap($W, $H, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
$ms = New-Object IO.MemoryStream
$mask.Save($ms, [Drawing.Imaging.ImageFormat]::Png); $mask.Dispose()
$mb = $ms.ToArray(); $ms.Dispose()
$bw.Write([int]$mb.Length); $bw.Write($mb)
# video
$bw.Write([int]$Frames)
for ($k = 0; $k -lt $Frames; $k++) { $bw.Write([int][Math]::Floor(($k + 1) * 1000 / 24)) }
for ($k = 0; $k -lt $Frames; $k++) {
    $bmp = Render-Frame ($k / $Frames)
    $ms = New-Object IO.MemoryStream
    $bmp.Save($ms, $jpg, $ep); $bmp.Dispose()
    $fb = $ms.ToArray(); $ms.Dispose()
    $bw.Write([int]$fb.Length); $bw.Write($fb)
}
$bw.Flush(); $len = $fs.Length; $bw.Close()
$ui.Dispose()
"wrote $OutTr ($len bytes, $($els.Count) elements, $Frames frames)"
