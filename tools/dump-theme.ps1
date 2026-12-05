param([string]$Path, [int]$Skip = 1)
$fs = [IO.File]::OpenRead($Path)
$br = New-Object IO.BinaryReader($fs, [Text.Encoding]::UTF8)
try {
    $hdr = $br.ReadBytes($Skip)
    "== $Path  len=$($fs.Length) magic=" + (($hdr | ForEach-Object { $_.ToString('X2') }) -join '')
    $sys = $br.ReadBoolean(); $n = $br.ReadInt32()
    "sysinfo=$sys count=$n"
    for ($i = 0; $i -lt $n; $i++) {
        $mode = $br.ReadInt32(); $sub = $br.ReadInt32(); $x = $br.ReadInt32(); $y = $br.ReadInt32()
        $mc = $br.ReadInt32(); $sc = $br.ReadInt32(); $font = $br.ReadString(); $size = $br.ReadSingle()
        $st = $br.ReadByte(); $un = $br.ReadByte(); $cs = $br.ReadByte()
        $a = $br.ReadByte(); $r = $br.ReadByte(); $g = $br.ReadByte(); $bl = $br.ReadByte()
        $txt = $br.ReadString()
        "[{0}] mode={1} sub={2} xy=({3},{4}) main={5} subc={6} font='{7}' {8} style={9} unit={10} cs={11} argb={12:X2}{13:X2}{14:X2}{15:X2} text='{16}'" -f $i, $mode, $sub, $x, $y, $mc, $sc, $font, $size, $st, $un, $cs, $a, $r, $g, $bl, $txt
    }
    $bj = $br.ReadBoolean(); $tp = $br.ReadBoolean(); $dir = $br.ReadInt32(); $ui = $br.ReadInt32(); $md = $br.ReadInt32()
    $yc = $br.ReadBoolean(); $jx = $br.ReadInt32(); $jy = $br.ReadInt32(); $jw = $br.ReadInt32(); $jh = $br.ReadInt32()
    $mb = $br.ReadBoolean(); $mx = $br.ReadInt32(); $my = $br.ReadInt32()
    "bj=$bj tp=$tp dir=$dir ui=$ui mode=$md yc=$yc jp=($jx,$jy,$jw,$jh) mb=$mb mbxy=($mx,$my) pos=$($fs.Position)"
    $rest = $br.ReadBytes(64)
    "rest: " + (($rest | ForEach-Object { $_.ToString('X2') }) -join ' ')
} finally { $br.Close() }
