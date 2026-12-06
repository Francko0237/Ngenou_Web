Add-Type -AssemblyName System.Drawing
$out = "d:\Projets\Flutter\Ngenou_Web\scripts\bi6.txt"
$lines = @()
$files = @(
  "web\favicon.png",
  "web\icons\Icon-192.png",
  "web\icons\Icon-512.png",
  "web\icons\Icon-maskable-192.png",
  "web\icons\Icon-maskable-512.png"
)
foreach ($f in $files) {
  $p = "d:\Projets\Flutter\Ngenou_Web\$f"
  if (Test-Path $p) {
    $img = [System.Drawing.Image]::FromFile($p)
    $lines += "$f : $($img.Width)x$($img.Height) px, $([math]::Round((Get-Item $p).Length/1KB,1)) KB"
    $img.Dispose()
  }
}
$lines | Out-File $out -Encoding UTF8
