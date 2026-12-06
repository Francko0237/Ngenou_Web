Add-Type -AssemblyName System.Drawing
$src = "d:\Projets\Flutter\Ngenou_Web\web\favicon.png"
$dst = "d:\Projets\Flutter\Ngenou_Web\web\favicon.png"

$img = [System.Drawing.Image]::FromFile($src)
$bmp = New-Object System.Drawing.Bitmap(32, 32)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.DrawImage($img, 0, 0, 32, 32)
$g.Dispose()
$img.Dispose()
$bmp.Save("d:\Projets\Flutter\Ngenou_Web\web\favicon_new.png", [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()

Remove-Item $dst -Force
Rename-Item "d:\Projets\Flutter\Ngenou_Web\web\favicon_new.png" "favicon.png"
$k = [math]::Round((Get-Item $dst).Length/1KB, 1)
Write-Output "favicon.png redimensionne en 32x32 - $k KB"
