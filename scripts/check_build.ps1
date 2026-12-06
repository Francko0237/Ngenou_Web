$out = "d:\Projets\Flutter\Ngenou_Web\scripts\build_info.txt"
$lines = @()
$js = Get-Item "d:\Projets\Flutter\Ngenou_Web\build\web\main.dart.js"
$lines += "main.dart.js size MB: " + [math]::Round($js.Length/1MB, 2)
$lines += "main.dart.js last write: " + $js.LastWriteTime
$lines += "Now: " + (Get-Date)
$fonts = Get-ChildItem "d:\Projets\Flutter\Ngenou_Web\build\web\assets\fonts" -ErrorAction SilentlyContinue
if ($fonts) {
  foreach ($f in $fonts) { $lines += "font: " + $f.Name + " (" + [math]::Round($f.Length/1KB,1) + " KB)" }
} else {
  $lines += "NO FONTS DIR in build/web/assets/fonts"
}
$lines | Out-File $out -Encoding UTF8
