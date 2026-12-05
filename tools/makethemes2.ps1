param(
    [string]$OutDir,
    [int]$Frames = 240,
    [string]$Only = ''
)
Add-Type -AssemblyName System.Drawing
$W = 320; $H = 240; $TAU = 2 * [Math]::PI
$DEG = [string][char]0x2103

function Get-C([int]$a, [string]$hex) {
    $c = [Drawing.ColorTranslator]::FromHtml($hex)
    [Drawing.Color]::FromArgb($a, $c.R, $c.G, $c.B)
}
function New-RR([single]$x, [single]$y, [single]$w, [single]$h, [single]$r) {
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
$sfC.Alignment = 'Center'; $sfC.LineAlignment = 'Center'; $sfC.FormatFlags = 'NoWrap,NoClip'
$sfL = New-Object Drawing.StringFormat
$sfL.Alignment = 'Near'; $sfL.LineAlignment = 'Center'; $sfL.FormatFlags = 'NoWrap,NoClip'

function Put-Text($g, [string]$s, [string]$font, [single]$pt, $color, [single]$x, [single]$y, [string]$align = 'C') {
    $f = New-Object Drawing.Font($font, $pt, [Drawing.FontStyle]::Bold, [Drawing.GraphicsUnit]::Point)
    $b = New-Object Drawing.SolidBrush($color)
    $sf = if ($align -eq 'L') { $sfL } else { $sfC }
    $g.DrawString($s, $f, $b, $x, $y, $sf)
    $b.Dispose(); $f.Dispose()
}
function Put-Panel($g, [single]$x, [single]$y, [single]$w, [single]$h, [single]$r, $fillTop, $fillBot, $border, $glow) {
    $path = New-RR $x $y $w $h $r
    $fill = New-Object Drawing.Drawing2D.LinearGradientBrush(
        (New-Object Drawing.PointF($x, ($y - 1))), (New-Object Drawing.PointF($x, ($y + $h + 1))), $fillTop, $fillBot)
    $g.FillPath($fill, $path)
    $pen = New-Object Drawing.Pen($border, 1)
    $g.DrawPath($pen, $path)
    if ($glow) {
        $gb = New-Object Drawing.Drawing2D.LinearGradientBrush(
            (New-Object Drawing.PointF(($x + $r - 1), $y)), (New-Object Drawing.PointF(($x + $w - $r + 1), $y)),
            $glow, [Drawing.Color]::FromArgb(0, $glow.R, $glow.G, $glow.B))
        $g.FillRectangle($gb, ($x + $r), $y, ($w - 2 * $r), 2); $gb.Dispose()
    }
    $pen.Dispose(); $fill.Dispose(); $path.Dispose()
}
function Put-Blob($g, [single]$cx, [single]$cy, [single]$rx, [single]$ry, $color) {
    $path = New-Object Drawing.Drawing2D.GraphicsPath
    $path.AddEllipse(($cx - $rx), ($cy - $ry), (2 * $rx), (2 * $ry))
    $pg = New-Object Drawing.Drawing2D.PathGradientBrush($path)
    $pg.CenterColor = $color
    $pg.SurroundColors = @([Drawing.Color]::FromArgb(0, $color.R, $color.G, $color.B))
    $pg.SetSigmaBellShape(1.0, 1.0)
    $g.FillPath($pg, $path); $pg.Dispose(); $path.Dispose()
}

$demo = @{
    '0,1' = "57$DEG"; '0,2' = '28%'; '0,3' = '5050MHz'; '0,4' = '65W'
    '1,1' = "62$DEG"; '1,2' = '45%'; '1,3' = '2100MHz'; '1,4' = '180W'
    '2,2' = '43%'; '2,4' = '18.2GB'; '3,1' = "41$DEG"; '3,2' = '3%'
    '4,1' = '310KB/s'; '4,2' = '2.4MB/s'; '5,1' = '1250RPM'; '5,3' = '2800RPM'
}
function Add-El([int]$mode, [int]$sub, [int]$x, [int]$y, [int]$main, [int]$subc, [single]$pt, [string]$hex, [string]$text, [string]$dm) {
    [void]$script:els.Add(@{ mode = $mode; sub = $sub; x = $x; y = $y; main = $main; subc = $subc; pt = $pt; hex = $hex; text = $text; demo = $dm })
}
function Add-S([int]$x, [int]$y, [int]$main, [int]$subc, [single]$pt, [string]$hex) {
    Add-El 0 1 $x $y $main $subc $pt $hex '' $demo["$main,$subc"]
}
function Add-Clock([int]$tx, [int]$ty, [single]$tpt, [string]$thex, [int]$wx, [int]$wy, [single]$wpt, [string]$whex, [int]$dx, [int]$dy, [single]$dpt, [string]$dhex) {
    Add-El 1 2 $tx $ty 0 0 $tpt $thex '18:04' '18:04'
    Add-El 2 0 $wx $wy 0 0 $wpt $whex 'Saturday' 'Saturday'
    Add-El 3 3 $dx $dy 0 0 $dpt $dhex '12/05' '12/05'
}

$jpg = [Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$ep = New-Object Drawing.Imaging.EncoderParameters(1)
$ep.Param[0] = New-Object Drawing.Imaging.EncoderParameter([Drawing.Imaging.Encoder]::Quality, [long]90)

function Build-Theme([string]$name, [string]$font, [int]$cs, [scriptblock]$uiBlock, [scriptblock]$elBlock, [scriptblock]$bgBlock, [double]$pvT = 0.12) {
    if ($Only -and $Only -ne $name) { return }
    $script:els = New-Object Collections.ArrayList
    $ui = New-Object Drawing.Bitmap($W, $H, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($ui)
    $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'; $g.PixelOffsetMode = 'HighQuality'
    $g.Clear([Drawing.Color]::Transparent)
    & $uiBlock $g
    $g.Dispose()
    & $elBlock

    function Render-Frame([double]$t) {
        $bmp = New-Object Drawing.Bitmap($W, $H, [Drawing.Imaging.PixelFormat]::Format24bppRgb)
        $gg = [Drawing.Graphics]::FromImage($bmp)
        $gg.SmoothingMode = 'AntiAlias'; $gg.PixelOffsetMode = 'HighQuality'; $gg.TextRenderingHint = 'AntiAliasGridFit'
        & $bgBlock $gg $t
        $gg.ResetClip()
        $gg.DrawImageUnscaled($ui, 0, 0)
        $gg.Dispose()
        $bmp
    }

    # preview
    $pv = Render-Frame $pvT
    $pv32 = New-Object Drawing.Bitmap($W, $H, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($pv32)
    $g.DrawImageUnscaled($pv, 0, 0); $g.TextRenderingHint = 'AntiAliasGridFit'
    foreach ($e in $script:els) { Put-Text $g $e.demo $font $e.pt (Get-C 255 $e.hex) $e.x $e.y }
    $g.Dispose()
    $big = New-Object Drawing.Bitmap(($W * 3), ($H * 3))
    $g = [Drawing.Graphics]::FromImage($big); $g.InterpolationMode = 'NearestNeighbor'; $g.PixelOffsetMode = 'Half'
    $g.DrawImage($pv32, 0, 0, ($W * 3), ($H * 3)); $g.Dispose()
    $big.Save((Join-Path $OutDir "${name}_preview.png"), [Drawing.Imaging.ImageFormat]::Png)
    $big.Dispose(); $pv.Dispose(); $pv32.Dispose()

    # .tr
    $out = Join-Path $OutDir "$name.tr"
    $fs = [IO.File]::Create($out)
    $bw = New-Object IO.BinaryWriter($fs, (New-Object Text.UTF8Encoding($false)))
    $bw.Write([byte[]](0xDD, 0xDC, 0xDD, 0xDC))
    $bw.Write([bool]$true)
    $bw.Write([int]$script:els.Count)
    foreach ($e in $script:els) {
        $c = [Drawing.ColorTranslator]::FromHtml($e.hex)
        $bw.Write([int]$e.mode); $bw.Write([int]$e.sub); $bw.Write([int]$e.x); $bw.Write([int]$e.y)
        $bw.Write([int]$e.main); $bw.Write([int]$e.subc)
        $bw.Write([string]$font); $bw.Write([single]$e.pt)
        $bw.Write([byte]1); $bw.Write([byte]3); $bw.Write([byte]$cs)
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
    $mask = New-Object Drawing.Bitmap($W, $H, [Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $ms = New-Object IO.MemoryStream
    $mask.Save($ms, [Drawing.Imaging.ImageFormat]::Png); $mask.Dispose()
    $mb = $ms.ToArray(); $ms.Dispose()
    $bw.Write([int]$mb.Length); $bw.Write($mb)
    $bw.Write([int]$Frames)
    for ($k = 0; $k -lt $Frames; $k++) { $bw.Write([int][Math]::Floor(($k + 1) * 1000 / 24)) }
    for ($k = 0; $k -lt $Frames; $k++) {
        $bmp = Render-Frame ($k / $Frames)
        $ms = New-Object IO.MemoryStream
        $bmp.Save($ms, $jpg, $ep); $bmp.Dispose()
        $fb = $ms.ToArray(); $ms.Dispose()
        $bw.Write([int]$fb.Length); $bw.Write($fb)
    }
    $bw.Flush(); $len = $fs.Length; $bw.Close(); $ui.Dispose()
    "wrote $out ($len bytes, $($script:els.Count) elements, $Frames frames)"
}

$YH = 'Microsoft YaHei'
$white = [Drawing.Color]::White

# =====================================================================
# 1. SYNTHWAVE GRID
# =====================================================================
$rndS = New-Object Random(11)
$swStars = 1..30 | ForEach-Object { @{ x = $rndS.Next(0, $W); y = $rndS.Next(0, 90); s = 1 + $rndS.NextDouble(); k = $rndS.Next(1, 4); p = $rndS.NextDouble() } }
$swBg = {
    param($g, $t)
    $sky = New-Object Drawing.Drawing2D.LinearGradientBrush((New-Object Drawing.Point(0, -1)), (New-Object Drawing.Point(0, 134)), $white, $white)
    $cb = New-Object Drawing.Drawing2D.ColorBlend(4)
    $cb.Colors = [Drawing.Color[]]@((Get-C 255 '#070118'), (Get-C 255 '#1E0A4A'), (Get-C 255 '#6A1B7A'), (Get-C 255 '#E0458A'))
    $cb.Positions = [single[]]@(0, 0.45, 0.8, 1)
    $sky.InterpolationColors = $cb
    $g.FillRectangle($sky, 0, 0, $W, 133); $sky.Dispose()
    foreach ($s in $swStars) {
        $al = [int](60 + 150 * (0.5 + 0.5 * [Math]::Sin($TAU * ($s.k * $t + $s.p))))
        $sb = New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb($al, 255, 255, 255))
        $g.FillEllipse($sb, [single]$s.x, [single]$s.y, [single]$s.s, [single]$s.s); $sb.Dispose()
    }
    # sun
    $cx = 160; $cy = 90; $r = 46
    Put-Blob $g $cx $cy 95 95 (Get-C 110 '#FF4FA0')
    $clip = New-Object Drawing.Region((New-Object Drawing.Rectangle(0, 0, $W, 133)))
    $frac = ($t * 6) % 1
    for ($i = 0; $i -lt 6; $i++) {
        $f = ($i + $frac) / 6
        $sy = $cy - 4 + $f * ($r + 6)
        $th = 1 + 6 * $f
        $clip.Exclude((New-Object Drawing.RectangleF(0, [single]$sy, $W, [single]$th)))
    }
    $g.Clip = $clip
    $sun = New-Object Drawing.Drawing2D.LinearGradientBrush((New-Object Drawing.Point(0, ($cy - $r - 1))), (New-Object Drawing.Point(0, ($cy + $r + 1))), (Get-C 255 '#FFE96B'), (Get-C 255 '#FF3F9E'))
    $g.FillEllipse($sun, ($cx - $r), ($cy - $r), (2 * $r), (2 * $r)); $sun.Dispose()
    $g.ResetClip(); $clip.Dispose()
    # ground
    $gr = New-Object Drawing.Drawing2D.LinearGradientBrush((New-Object Drawing.Point(0, 131)), (New-Object Drawing.Point(0, 241)), (Get-C 255 '#1B0338'), (Get-C 255 '#04000C'))
    $g.FillRectangle($gr, 0, 132, $W, 108); $gr.Dispose()
    $pen = New-Object Drawing.Pen((Get-C 190 '#FF3CAC'), 1)
    for ($i = -14; $i -le 14; $i++) { $g.DrawLine($pen, [single](160 + $i * 7), 132, [single](160 + $i * 46), 240) }
    $frac2 = ($t * 8) % 1
    for ($j = 0; $j -lt 10; $j++) {
        $f = ($j + $frac2) / 10
        $y = 132 + 108 * [Math]::Pow($f, 2.1)
        $hp = New-Object Drawing.Pen([Drawing.Color]::FromArgb([int](70 + 170 * $f), 0, 229, 255), 1)
        $g.DrawLine($hp, 0, [single]$y, $W, [single]$y); $hp.Dispose()
    }
    $pen.Dispose()
    $hz = New-Object Drawing.SolidBrush((Get-C 255 '#FF8AD8'))
    $g.FillRectangle($hz, 0, 131, $W, 2); $hz.Dispose()
}
$swUi = {
    param($g)
    $ft = [Drawing.Color]::FromArgb(120, 10, 2, 30); $fb = [Drawing.Color]::FromArgb(150, 10, 2, 30)
    foreach ($c in @(@{ x = 8; t = 'CPU'; a = '#5CF2FF' }, @{ x = 228; t = 'GPU'; a = '#FF8AD8' })) {
        Put-Panel $g $c.x 42 84 82 9 $ft $fb (Get-C 140 $c.a) (Get-C 255 $c.a)
        Put-Text $g $c.t 'Segoe UI' 8.5 (Get-C 255 $c.a) ($c.x + 42) 54
    }
    Put-Panel $g 6 136 308 98 9 ([Drawing.Color]::FromArgb(150, 8, 2, 26)) ([Drawing.Color]::FromArgb(185, 4, 0, 14)) (Get-C 150 '#FF3CAC') (Get-C 255 '#00E5FF')
    $dim = Get-C 255 '#C9A6E8'
    $lab = @(@('CPU CLOCK', 'CPU POWER', 'GPU CLOCK', 'GPU POWER'), @('RAM', 'SSD', 'NET DOWN', 'CPU FAN'))
    for ($r = 0; $r -lt 2; $r++) { for ($c = 0; $c -lt 4; $c++) { Put-Text $g $lab[$r][$c] 'Segoe UI' 6 $dim (45 + 77 * $c) (148 + 48 * $r) } }
    $sp = New-Object Drawing.Pen([Drawing.Color]::FromArgb(60, 255, 255, 255), 1)
    $g.DrawLine($sp, 16, 185, 304, 185)
    foreach ($x in 83, 160, 237) { $g.DrawLine($sp, $x, 144, $x, 178); $g.DrawLine($sp, $x, 192, $x, 226) }
    $sp.Dispose()
}
$swEl = {
    Add-Clock 56 21 20 '#FFFFFF' 256 13 9 '#5CF2FF' 256 30 11 '#FFFFFF'
    Add-S 50 79 0 1 21 '#FFFFFF';  Add-S 50 108 0 2 12 '#FFE96B'
    Add-S 270 79 1 1 21 '#FFFFFF'; Add-S 270 108 1 2 12 '#FFE96B'
    Add-S 45 166 0 3 10 '#5CF2FF';  Add-S 122 166 0 4 11 '#FFFFFF'
    Add-S 199 166 1 3 10 '#FF8AD8'; Add-S 276 166 1 4 11 '#FFFFFF'
    Add-S 45 214 2 2 11 '#FFFFFF';  Add-S 122 214 3 1 11 '#FFFFFF'
    Add-S 199 214 4 2 9 '#FFFFFF';  Add-S 276 214 5 1 9 '#FFFFFF'
}
Build-Theme 'SynthwaveGrid' $YH 134 $swUi $swEl $swBg 0.07

# =====================================================================
# 2. MATRIX TERMINAL
# =====================================================================
$rndM = New-Object Random(23)
$mxChars = '0123456789ABCDEFGHJKLMNPQRSTUVWXYZ#$%&*+-<>=/'.ToCharArray()
$mxCols = 0..31 | ForEach-Object {
    @{ k = $rndM.Next(1, 4); p = $rndM.NextDouble(); L = $rndM.Next(6, 15); ch = (0..19 | ForEach-Object { [string]$mxChars[$rndM.Next(0, $mxChars.Length)] }) }
}
$mxFont = New-Object Drawing.Font('Consolas', 7.5, [Drawing.FontStyle]::Bold, [Drawing.GraphicsUnit]::Point)
$mxBr = 0..16 | ForEach-Object { $b = $_ / 16.0; New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(255, [int](20 * $b), [int](40 + 215 * $b), [int](20 + 70 * $b))) }
$mxHead = New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(255, 215, 255, 225))
$mxBg = {
    param($g, $t)
    $g.Clear([Drawing.Color]::FromArgb(255, 0, 5, 2))
    for ($c = 0; $c -lt 32; $c++) {
        $col = $mxCols[$c]
        $head = ((($col.k * $t + $col.p) % 1) * (20 + $col.L))
        for ($r = 0; $r -lt 20; $r++) {
            $d = $head - $r
            if ($d -ge 0 -and $d -lt $col.L) {
                $br = if ($d -lt 1) { $mxHead } else { $mxBr[[int](16 * (1 - $d / $col.L))] }
                $g.DrawString($col.ch[$r], $mxFont, $br, [single]($c * 10 + 5), [single]($r * 12 + 6), $sfC)
            }
        }
    }
}
$mxRows = 58, 89, 120, 151, 182, 213
$mxUi = {
    param($g)
    $ft = [Drawing.Color]::FromArgb(165, 0, 8, 3); $fb = [Drawing.Color]::FromArgb(190, 0, 4, 1)
    $gr = Get-C 255 '#00FF66'
    Put-Panel $g 4 4 312 30 5 $ft $fb (Get-C 160 '#00FF66') $null
    Put-Panel $g 4 40 312 196 5 $ft $fb (Get-C 160 '#00FF66') $null
    $sp = New-Object Drawing.Pen((Get-C 55 '#00FF66'), 1)
    $g.DrawLine($sp, 92, 10, 92, 28); $g.DrawLine($sp, 232, 10, 232, 28)
    $names = 'CPU', 'GPU', 'RAM', 'SSD', 'NET', 'FAN'
    for ($i = 0; $i -lt 6; $i++) {
        $y = $mxRows[$i]
        Put-Text $g ('>' + $names[$i]) 'Consolas' 11 $gr 9 $y 'L'
        if ($i -lt 5) { $g.DrawLine($sp, 10, ($y + 15.5), 310, ($y + 15.5)) }
    }
    $dim = Get-C 255 '#4FBF7A'
    $subs = @(@('USE', 'FREE'), @('TMP', 'ACT'), @('DN', 'UP'), @('CPU', 'PUMP'))
    for ($i = 0; $i -lt 4; $i++) {
        $y = $mxRows[$i + 2]
        Put-Text $g $subs[$i][0] 'Consolas' 7 $dim 54 $y 'L'
        Put-Text $g $subs[$i][1] 'Consolas' 7 $dim 178 $y 'L'
    }
    $sp.Dispose()
}
$mxEl = {
    Add-Clock 48 19 15 '#C8FFD8' 162 19 10 '#00FF66' 274 19 12 '#C8FFD8'
    $v = '#D6FFE0'
    foreach ($m in 0, 1) {
        $y = $mxRows[$m]
        Add-S 74 $y $m 1 12 '#FFFFFF'; Add-S 124 $y $m 2 11 $v; Add-S 192 $y $m 3 11 '#00FF66'; Add-S 274 $y $m 4 11 $v
    }
    Add-S 116 $mxRows[2] 2 2 11 $v; Add-S 256 $mxRows[2] 2 4 11 $v
    Add-S 116 $mxRows[3] 3 1 11 $v; Add-S 256 $mxRows[3] 3 2 11 $v
    Add-S 118 $mxRows[4] 4 2 10 $v; Add-S 258 $mxRows[4] 4 1 10 $v
    Add-S 118 $mxRows[5] 5 1 10 $v; Add-S 258 $mxRows[5] 5 3 10 $v
}
Build-Theme 'MatrixTerminal' 'Consolas' 0 $mxUi $mxEl $mxBg 0.3

# =====================================================================
# 3. EMBER GAUGES
# =====================================================================
$rndE = New-Object Random(5)
$embers = 1..70 | ForEach-Object {
    @{ x = $rndE.Next(0, $W); p = $rndE.NextDouble(); k = $rndE.Next(1, 3); s = 1.2 + $rndE.NextDouble() * 1.8; sw = 4 + $rndE.NextDouble() * 10; k2 = $rndE.Next(1, 4); p2 = $rndE.NextDouble(); hot = $rndE.NextDouble() }
}
$emBg = {
    param($g, $t)
    $base = New-Object Drawing.Drawing2D.LinearGradientBrush((New-Object Drawing.Point(0, -1)), (New-Object Drawing.Point(0, 241)), (Get-C 255 '#0A0406'), (Get-C 255 '#3A0E05'))
    $g.FillRectangle($base, 0, 0, $W, $H); $base.Dispose()
    $pulse = 0.5 + 0.5 * [Math]::Sin($TAU * 2 * $t)
    Put-Blob $g 160 262 260 (120 + 14 * $pulse) ([Drawing.Color]::FromArgb([int](150 + 50 * $pulse), 255, 98, 20))
    Put-Blob $g (90 + 30 * [Math]::Sin($TAU * $t)) 250 120 70 ([Drawing.Color]::FromArgb(110, 255, 190, 60))
    Put-Blob $g (230 + 30 * [Math]::Cos($TAU * $t)) 250 120 70 ([Drawing.Color]::FromArgb(110, 255, 60, 40))
    foreach ($e in $embers) {
        $pr = ($e.k * $t + $e.p) % 1
        $y = $H + 8 - $pr * ($H + 16)
        $x = $e.x + $e.sw * [Math]::Sin($TAU * ($e.k2 * $t + $e.p2))
        $al = [int](255 * [Math]::Pow(1 - $pr, 0.8))
        $gc = [int](90 + 130 * $e.hot)
        $halo = New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb([int]($al / 5), 255, 120, 30))
        $g.FillEllipse($halo, [single]($x - $e.s * 1.5), [single]($y - $e.s * 1.5), [single]($e.s * 4), [single]($e.s * 4)); $halo.Dispose()
        $sb = New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb($al, 255, $gc, 40))
        $g.FillEllipse($sb, [single]$x, [single]$y, [single]$e.s, [single]$e.s); $sb.Dispose()
    }
}
$emRings = @(@{ cx = 84; t = 'CPU'; a1 = '#FFD166'; a2 = '#FF6A1F'; m = 0 }, @{ cx = 236; t = 'GPU'; a1 = '#FF8FA3'; a2 = '#E0245E'; m = 1 })
$emTiles = @(
    @{ x = 6;   t = 'RAM'; a = '#FFD166'; l1 = 'USED'; l2 = 'FREE';   e1 = @(2, 2); e2 = @(2, 4); pt = 9.5 },
    @{ x = 85;  t = 'SSD'; a = '#FF9F45'; l1 = 'TEMP'; l2 = 'ACTIVE'; e1 = @(3, 1); e2 = @(3, 2); pt = 9.5 },
    @{ x = 164; t = 'NET'; a = '#FF7A59'; l1 = 'DOWN'; l2 = 'UP';     e1 = @(4, 2); e2 = @(4, 1); pt = 8.5 },
    @{ x = 243; t = 'FAN'; a = '#FF5C7A'; l1 = 'CPU';  l2 = 'PUMP';   e1 = @(5, 1); e2 = @(5, 3); pt = 8.5 }
)
$emUi = {
    param($g)
    $cy = 100; $r = 58
    $hl = New-Object Drawing.Drawing2D.LinearGradientBrush((New-Object Drawing.Point(5, 0)), (New-Object Drawing.Point(315, 0)), $white, $white)
    $cb = New-Object Drawing.Drawing2D.ColorBlend(3)
    $cb.Colors = [Drawing.Color[]]@((Get-C 0 '#FF8A3D'), (Get-C 220 '#FF8A3D'), (Get-C 0 '#FF8A3D')); $cb.Positions = [single[]]@(0, 0.5, 1)
    $hl.InterpolationColors = $cb
    $g.FillRectangle($hl, 6, 33, 308, 1); $hl.Dispose()
    foreach ($ring in $emRings) {
        $cx = $ring.cx
        $disc = New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(165, 12, 5, 6))
        $g.FillEllipse($disc, ($cx - $r), ($cy - $r), (2 * $r), (2 * $r)); $disc.Dispose()
        $track = New-Object Drawing.Pen([Drawing.Color]::FromArgb(40, 255, 255, 255), 5)
        $g.DrawEllipse($track, ($cx - $r + 3), ($cy - $r + 3), (2 * $r - 6), (2 * $r - 6)); $track.Dispose()
        $ab = New-Object Drawing.Drawing2D.LinearGradientBrush((New-Object Drawing.Point(($cx - $r - 1), 0)), (New-Object Drawing.Point(($cx + $r + 1), 0)), (Get-C 255 $ring.a1), (Get-C 255 $ring.a2))
        $ap = New-Object Drawing.Pen($ab, 5); $ap.StartCap = 'Round'; $ap.EndCap = 'Round'
        $g.DrawArc($ap, ($cx - $r + 3), ($cy - $r + 3), (2 * $r - 6), (2 * $r - 6), 135, 270); $ap.Dispose(); $ab.Dispose()
        $ip = New-Object Drawing.Pen((Get-C 70 $ring.a1), 1)
        $g.DrawEllipse($ip, ($cx - $r + 10), ($cy - $r + 10), (2 * $r - 20), (2 * $r - 20)); $ip.Dispose()
        Put-Text $g $ring.t 'Segoe UI' 8.5 (Get-C 255 $ring.a1) $cx ($cy - 33)
    }
    foreach ($t in $emTiles) {
        Put-Panel $g $t.x 168 71 68 8 ([Drawing.Color]::FromArgb(150, 16, 6, 6)) ([Drawing.Color]::FromArgb(185, 8, 2, 2)) (Get-C 130 $t.a) (Get-C 255 $t.a)
        $cx = $t.x + 35.5
        Put-Text $g $t.t 'Segoe UI' 7.5 (Get-C 255 $t.a) $cx 177
        $dim = Get-C 255 '#C9A08A'
        Put-Text $g $t.l1 'Segoe UI' 5.5 $dim $cx 188
        Put-Text $g $t.l2 'Segoe UI' 5.5 $dim $cx 211
    }
}
$emEl = {
    Add-Clock 42 17 15 '#FFFFFF' 160 17 10 '#FFC27A' 282 17 12 '#FFFFFF'
    foreach ($ring in $emRings) {
        $cx = $ring.cx; $m = $ring.m
        Add-S $cx 93 $m 1 21 '#FFFFFF'
        Add-S ($cx - 25) 121 $m 2 11 '#FFFFFF'
        Add-S ($cx + 26) 121 $m 4 11 $ring.a1
        Add-S $cx 140 $m 3 8 '#FFD9B0'
    }
    foreach ($t in $emTiles) {
        $cx = [int]($t.x + 35)
        Add-S $cx 199 $t.e1[0] $t.e1[1] $t.pt '#FFFFFF'
        Add-S $cx 223 $t.e2[0] $t.e2[1] $t.pt '#FFFFFF'
    }
}
Build-Theme 'EmberGauges' $YH 134 $emUi $emEl $emBg 0.2

# =====================================================================
# 4. OCEAN CLOCK (minimal)
# =====================================================================
$rndO = New-Object Random(31)
$ocStars = 1..45 | ForEach-Object { @{ x = $rndO.Next(0, $W); y = $rndO.Next(0, 125); s = 0.9 + $rndO.NextDouble() * 1.3; k = $rndO.Next(1, 4); p = $rndO.NextDouble() } }
$ocWaves = @(
    @{ base = 138; A = 5; l = 150; k = 1;  ph = 0.0; A2 = 2; l2 = 60; k2 = 2; hex = '#2A86A8'; al = 150 },
    @{ base = 160; A = 6; l = 190; k = -1; ph = 0.3; A2 = 2; l2 = 75; k2 = 1; hex = '#1B6C8C'; al = 185 },
    @{ base = 186; A = 7; l = 230; k = 1;  ph = 0.6; A2 = 3; l2 = 90; k2 = 2; hex = '#104C68'; al = 215 },
    @{ base = 212; A = 6; l = 170; k = -2; ph = 0.1; A2 = 2; l2 = 55; k2 = 1; hex = '#082F47'; al = 240 }
)
$ocBg = {
    param($g, $t)
    $sky = New-Object Drawing.Drawing2D.LinearGradientBrush((New-Object Drawing.Point(0, -1)), (New-Object Drawing.Point(0, 241)), $white, $white)
    $cb = New-Object Drawing.Drawing2D.ColorBlend(3)
    $cb.Colors = [Drawing.Color[]]@((Get-C 255 '#020818'), (Get-C 255 '#0A2748'), (Get-C 255 '#125A7C')); $cb.Positions = [single[]]@(0, 0.5, 1)
    $sky.InterpolationColors = $cb
    $g.FillRectangle($sky, 0, 0, $W, $H); $sky.Dispose()
    foreach ($s in $ocStars) {
        $al = [int](50 + 170 * (0.5 + 0.5 * [Math]::Sin($TAU * ($s.k * $t + $s.p))))
        $sb = New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb($al, 255, 255, 255))
        $g.FillEllipse($sb, [single]$s.x, [single]$s.y, [single]$s.s, [single]$s.s); $sb.Dispose()
    }
    $mp = 0.5 + 0.5 * [Math]::Sin($TAU * $t)
    Put-Blob $g 284 26 (52 + 6 * $mp) (52 + 6 * $mp) (Get-C 120 '#9FDFFF')
    $moon = New-Object Drawing.SolidBrush((Get-C 255 '#EAF8FF'))
    $g.FillEllipse($moon, 273, 15, 22, 22); $moon.Dispose()
    Put-Blob $g 160 150 220 34 (Get-C 70 '#7FDBFF')
    foreach ($wv in $ocWaves) {
        $pts = New-Object 'Collections.Generic.List[Drawing.PointF]'
        $pts.Add((New-Object Drawing.PointF(-2, ($H + 2))))
        for ($x = -2; $x -le $W + 2; $x += 4) {
            $y = $wv.base + $wv.A * [Math]::Sin($TAU * ($x / $wv.l + $wv.k * $t + $wv.ph)) + $wv.A2 * [Math]::Sin($TAU * ($x / $wv.l2 - $wv.k2 * $t))
            $pts.Add((New-Object Drawing.PointF([single]$x, [single]$y)))
        }
        $pts.Add((New-Object Drawing.PointF(($W + 2), ($H + 2))))
        $wb = New-Object Drawing.SolidBrush((Get-C $wv.al $wv.hex))
        $g.FillPolygon($wb, $pts.ToArray()); $wb.Dispose()
    }
}
$ocCards = @(@{ x = 6; t = 'CPU'; a = '#7FDBFF'; m = 0 }, @{ x = 163; t = 'GPU'; a = '#8FF5D2'; m = 1 })
$ocChips = @(
    @{ x = 6;   t = 'RAM';  a = '#FFD98A'; e = @(2, 2); pt = 11 },
    @{ x = 85;  t = 'SSD';  a = '#8FF5D2'; e = @(3, 1); pt = 11 },
    @{ x = 164; t = 'DOWN'; a = '#7FDBFF'; e = @(4, 2); pt = 9 },
    @{ x = 243; t = 'FAN';  a = '#FFA8C8'; e = @(5, 1); pt = 9 }
)
$ocUi = {
    param($g)
    $ft = [Drawing.Color]::FromArgb(125, 3, 12, 28); $fb = [Drawing.Color]::FromArgb(160, 2, 8, 20)
    $dim = Get-C 255 '#9DB9D6'
    foreach ($c in $ocCards) {
        $x = $c.x
        Put-Panel $g $x 120 151 56 9 $ft $fb (Get-C 110 $c.a) (Get-C 255 $c.a)
        $chip = New-RR ($x + 9) 129 34 15 4
        $cbr = New-Object Drawing.SolidBrush((Get-C 235 $c.a))
        $g.FillPath($cbr, $chip); $cbr.Dispose(); $chip.Dispose()
        Put-Text $g $c.t 'Segoe UI' 8 ([Drawing.Color]::FromArgb(255, 3, 14, 30)) ($x + 26) 136.5
        Put-Text $g 'LOAD' 'Segoe UI' 6 $dim ($x + 10) 163 'L'
        Put-Text $g 'PWR' 'Segoe UI' 6 $dim ($x + 86) 163 'L'
    }
    foreach ($c in $ocChips) {
        Put-Panel $g $c.x 182 71 52 9 $ft $fb (Get-C 110 $c.a) (Get-C 255 $c.a)
        Put-Text $g $c.t 'Segoe UI' 7.5 (Get-C 255 $c.a) ($c.x + 35.5) 194
    }
}
$ocEl = {
    Add-Clock 160 50 44 '#FFFFFF' 108 99 12 '#9FE8FF' 226 99 12 '#FFFFFF'
    foreach ($c in $ocCards) {
        $x = $c.x; $m = $c.m
        Add-S ($x + 98) 137 $m 1 17 '#FFFFFF'
        Add-S ($x + 54) 162 $m 2 11 '#FFFFFF'
        Add-S ($x + 128) 162 $m 4 10.5 $c.a
    }
    foreach ($c in $ocChips) { Add-S ([int]($c.x + 35)) 216 $c.e[0] $c.e[1] $c.pt '#FFFFFF' }
}
Build-Theme 'OceanClock' $YH 134 $ocUi $ocEl $ocBg 0.15
