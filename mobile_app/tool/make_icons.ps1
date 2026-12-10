# Uygulama simgelerini üretir: lacivert zemin üzerinde /ə/ ve altında açık bir sözlük.
# Ortada krem şva (ə), iki yanında bordo eğik çizgi (sözlüklerde okunuş /…/ arasında yazılır;
# ə İngilizcenin en sık sesidir ve Türkçede yoktur), altta iki sayfası açık kitap.
# Çizim 512 birimlik bir karede tanımlanır ve her boyuta ölçeklenir (lib/widgets/app_logo.dart ile aynı oranlar).
# Çalıştırma (mobile_app klasöründe):
#   powershell -ExecutionPolicy Bypass -File tool\make_icons.ps1
param([string]$Root = (Split-Path $PSScriptRoot))
Add-Type -AssemblyName System.Drawing

$fonts = New-Object System.Drawing.Text.PrivateFontCollection
$fonts.AddFontFile("$Root\assets\fonts\LibreBaskerville-Bold.ttf")
$fonts.AddFontFile("$Root\assets\fonts\LibreBaskerville-Regular.ttf")
$family = $fonts.Families[0]

function Rgb([int]$r, [int]$g, [int]$b) { [System.Drawing.Color]::FromArgb(255, $r, $g, $b) }
$navy      = Rgb 0x1F 0x3A 0x5F
$navyLight = Rgb 0x2A 0x4C 0x78
$navyDark  = Rgb 0x16 0x30 0x4F
$cream     = Rgb 0xF6 0xEB 0xD5
$page      = Rgb 0xE4 0xD3 0xB0   # sağ sayfa: biraz gölgeli krem
$rose      = Rgb 0xC2 0x50 0x5C
$schwa = [string][char]0x0259

function P([double]$x, [double]$y) { New-Object System.Drawing.PointF([single]$x, [single]$y) }

# 512 birimlik tasarım karesindeki parçalar (içerik dikeyde ortalı).
$slashH = 140; $slashW = 22; $slant = $slashH * 0.32; $slashY = 184
function New-Slash([double]$cx) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $t = $slashY - $slashH / 2; $b = $slashY + $slashH / 2
    $p.AddPolygon([System.Drawing.PointF[]]@(
        (P ($cx - $slant / 2 - $slashW / 2) $b), (P ($cx + $slant / 2 - $slashW / 2) $t),
        (P ($cx + $slant / 2 + $slashW / 2) $t), (P ($cx - $slant / 2 + $slashW / 2) $b)))
    return $p
}
function New-Schwa {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $p.AddString($schwa, $family, [int][System.Drawing.FontStyle]::Bold, [single]210, (P 0 0),
        [System.Drawing.StringFormat]::GenericTypographic)
    $bd = $p.GetBounds()
    # Şvanın görünen yüksekliği çubuğun ~%84'ü; glif çubukların ortasına yerleşir.
    $k = ($slashH * 0.84) / $bd.Height
    $m = New-Object System.Drawing.Drawing2D.Matrix
    $m.Translate([single](256 - $bd.Width * $k / 2), [single]($slashY - $bd.Height * $k / 2))
    $m.Scale([single]$k, [single]$k)
    $m.Translate([single](-$bd.X), [single](-$bd.Y))
    $p.Transform($m)
    return $p
}
# Açık kitap: iki kıvrık sayfa, ortada sırt boşluğu. $dir = -1 sol sayfa, 1 sağ sayfa.
function New-Page([int]$dir) {
    $x = { param($v) 256 + $dir * $v }
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $p.AddBezier((P (& $x 3) 398), (P (& $x 50) 370), (P (& $x 110) 364), (P (& $x 168) 376))
    $p.AddLine((P (& $x 168) 376), (P (& $x 168) 320))
    $p.AddBezier((P (& $x 168) 320), (P (& $x 110) 308), (P (& $x 50) 314), (P (& $x 3) 342))
    $p.CloseFigure()
    return $p
}

# $size: görsel boyutu; $bg: 'rounded' | 'square' | 'none'; $scale: içeriğin büyüklüğü (0.92 = tam simge)
function New-Logo([int]$size, [string]$bg, [double]$scale, [string]$path, [bool]$mono = $false) {
    $bmp = New-Object System.Drawing.Bitmap($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'
    $g.PixelOffsetMode = 'HighQuality'
    $g.Clear([System.Drawing.Color]::Transparent)

    if ($bg -ne 'none') {
        $grad = New-Object System.Drawing.Drawing2D.LinearGradientBrush((P 0 0), (P $size $size), $navyLight, $navyDark)
        if ($bg -eq 'square') { $g.FillRectangle($grad, 0, 0, $size, $size) }
        else {
            $r = $size * 0.234; $d = $r * 2; $p = New-Object System.Drawing.Drawing2D.GraphicsPath
            $p.AddArc(0, 0, $d, $d, 180, 90); $p.AddArc($size - $d, 0, $d, $d, 270, 90)
            $p.AddArc($size - $d, $size - $d, $d, $d, 0, 90); $p.AddArc(0, $size - $d, $d, $d, 90, 90)
            $p.CloseFigure(); $g.FillPath($grad, $p)
        }
    }

    # Tasarım karesini görsele ölçekle: içerik merkezde, büyüklüğü $scale ile.
    $k = $size / 512 * $scale / 0.92
    $m = New-Object System.Drawing.Drawing2D.Matrix
    $m.Translate([single]($size / 2), [single]($size / 2))
    $m.Scale([single]$k, [single]$k)
    $m.Translate(-256, -256)
    $g.Transform = $m

    $creamB = New-Object System.Drawing.SolidBrush($cream)
    $roseB = if ($mono) { $creamB } else { New-Object System.Drawing.SolidBrush($rose) }
    $pageB = if ($mono) { $creamB } else { New-Object System.Drawing.SolidBrush($page) }
    $g.FillPath($roseB, (New-Slash 156))
    # GDI+ bu yazı tipinin kalın kesimini ince çizer; kenar çizgisiyle uygulamadaki kalın ə'ya eşitlenir.
    $sw = New-Schwa; $g.FillPath($creamB, $sw)
    $pen = New-Object System.Drawing.Pen($cream, [single]7); $pen.LineJoin = 'Round'; $g.DrawPath($pen, $sw)
    $g.FillPath($roseB, (New-Slash 356))
    $g.FillPath($creamB, (New-Page -1))
    $g.FillPath($pageB, (New-Page 1))

    $g.Dispose()
    $dir = Split-Path $path
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Output "$path ($size px)"
}

$res = "$Root\android\app\src\main\res"
$densities = @{ 'mdpi' = 1.0; 'hdpi' = 1.5; 'xhdpi' = 2.0; 'xxhdpi' = 3.0; 'xxxhdpi' = 4.0 }
foreach ($k in $densities.Keys) {
    $f = $densities[$k]
    # Eski Android sürümleri: 48dp yuvarlak köşeli kare
    New-Logo ([int](48 * $f)) 'rounded' 0.92 "$res\mipmap-$k\ic_launcher.png"
    # Uyarlanabilir simge ön katmanı: 108dp, içerik ortadaki 66dp güvenli alanda
    New-Logo ([int](108 * $f)) 'none' 0.60 "$res\mipmap-$k\ic_launcher_foreground.png"
    # Temalı (tek renkli) simge: sistem kendi rengiyle boyar
    New-Logo ([int](108 * $f)) 'none' 0.60 "$res\mipmap-$k\ic_launcher_monochrome.png" $true
    # Android 11 ve öncesi açılış ekranı logosu (96dp)
    New-Logo ([int](96 * $f)) 'rounded' 0.92 "$res\drawable-$k\splash_logo.png"
}

$web = "$Root\web"
New-Logo 192 'rounded' 0.92 "$web\icons\Icon-192.png"
New-Logo 512 'rounded' 0.92 "$web\icons\Icon-512.png"
New-Logo 192 'square' 0.72 "$web\icons\Icon-maskable-192.png"
New-Logo 512 'square' 0.72 "$web\icons\Icon-maskable-512.png"
New-Logo 32 'rounded' 1.0 "$web\favicon.png"
