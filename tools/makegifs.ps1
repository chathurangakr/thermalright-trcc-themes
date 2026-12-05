param(
    [string]$TrDir,                 # folder with .tr files
    [string]$OutDir,                # where the .gif files go
    [string]$Ffmpeg = 'ffmpeg',     # path to ffmpeg.exe
    [string]$Work = (Join-Path $env:TEMP 'trcc-gif-work'),
    [int]$Step = 3                  # use every Nth frame (24 fps source)
)
# Renders an animated GIF preview for each .tr theme: the theme's own video frames
# with sample sensor values drawn where Thermalright Control Center would draw the live ones.
Add-Type -AssemblyName System.Drawing
$DEG = [string][char]0x2103
$demo = @{
    '0,1' = "57$DEG"; '0,2' = '28%'; '0,3' = '5050MHz'; '0,4' = '65W'
    '1,1' = "62$DEG"; '1,2' = '45%'; '1,3' = '2100MHz'; '1,4' = '180W'
    '2,2' = '43%'; '2,4' = '18.2GB'; '3,1' = "41$DEG"; '3,2' = '3%'
    '4,1' = '310KB/s'; '4,2' = '2.4MB/s'; '5,1' = '1250RPM'; '5,3' = '2800RPM'
}
$sf = New-Object Drawing.StringFormat
$sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'; $sf.FormatFlags = 'NoWrap,NoClip'
New-Item -ItemType Directory -Force $OutDir, $Work | Out-Null
$fps = [Math]::Round(24 / $Step, 2)

foreach ($tr in Get-ChildItem $TrDir -Filter *.tr) {
    $name = $tr.BaseName
    $dir = Join-Path $Work $name
    New-Item -ItemType Directory -Force $dir | Out-Null
    Get-ChildItem $dir -Filter *.png | Remove-Item -Confirm:$false
    $fs = [IO.File]::OpenRead($tr.FullName)
    $br = New-Object IO.BinaryReader($fs, [Text.Encoding]::UTF8)
    [void]$br.ReadBytes(4); [void]$br.ReadBoolean(); $count = $br.ReadInt32()
    $els = @()
    for ($i = 0; $i -lt $count; $i++) {
        $e = @{ mode = $br.ReadInt32(); sub = $br.ReadInt32(); x = $br.ReadInt32(); y = $br.ReadInt32(); main = $br.ReadInt32(); subc = $br.ReadInt32(); font = $br.ReadString(); pt = $br.ReadSingle() }
        $e.style = $br.ReadByte(); [void]$br.ReadBytes(2)
        $a = $br.ReadByte(); $r = $br.ReadByte(); $g2 = $br.ReadByte(); $b = $br.ReadByte()
        $e.color = [Drawing.Color]::FromArgb($a, $r, $g2, $b)
        $e.text = $br.ReadString()
        if ($e.mode -eq 0) { $e.text = $demo["$($e.main),$($e.subc)"] }
        $els += $e
    }
    [void]$br.ReadBytes(40 + 10240)
    $maskLen = $br.ReadInt32(); [void]$br.ReadBytes($maskLen)
    $n = $br.ReadInt32(); [void]$br.ReadBytes(4 * $n)
    $out = 0
    for ($k = 0; $k -lt $n; $k++) {
        $len = $br.ReadInt32(); $bytes = $br.ReadBytes($len)
        if ($k % $Step) { continue }
        $ms = New-Object IO.MemoryStream(, $bytes)
        $src = [Drawing.Image]::FromStream($ms)
        $bmp = New-Object Drawing.Bitmap($src.Width, $src.Height, [Drawing.Imaging.PixelFormat]::Format24bppRgb)
        $g = [Drawing.Graphics]::FromImage($bmp)
        $g.DrawImageUnscaled($src, 0, 0); $g.TextRenderingHint = 'AntiAliasGridFit'
        foreach ($e in $els) {
            $f = New-Object Drawing.Font($e.font, $e.pt, [Drawing.FontStyle]$e.style, [Drawing.GraphicsUnit]::Point)
            $sb = New-Object Drawing.SolidBrush($e.color)
            $g.DrawString($e.text, $f, $sb, [single]$e.x, [single]$e.y, $sf); $sb.Dispose(); $f.Dispose()
        }
        $g.Dispose(); $src.Dispose(); $ms.Dispose()
        $bmp.Save((Join-Path $dir ('f{0:d3}.png' -f $out)), [Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
        $out++
    }
    $br.Close()
    $gif = Join-Path $OutDir "$name.gif"
    $vf = 'split[a][b];[a]palettegen=max_colors=160:stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle'
    & $Ffmpeg -y -loglevel error -framerate $fps -i (Join-Path $dir 'f%03d.png') -vf $vf -loop 0 $gif
    "{0}: {1} frames -> {2:N1} MB" -f $name, $out, ((Get-Item $gif).Length / 1MB)
}
