$out = "d:\Projets\Flutter\Ngenou_Web\scripts\final_info.txt"
$lines = @()
$fav = Get-Item "d:\Projets\Flutter\Ngenou_Web\build\web\favicon.png"
$lines += "favicon: $($fav.Length) bytes"
$js = Get-Item "d:\Projets\Flutter\Ngenou_Web\build\web\main.dart.js"
$lines += "main.dart.js: $([math]::Round($js.Length/1MB,2)) MB, write: $($js.LastWriteTime)"
$lines += "now: $(Get-Date)"
$icons = Get-ChildItem "d:\Projets\Flutter\Ngenou_Web\build\web\icons"
foreach ($i in $icons) { $lines += "icon: $($i.Name) $([math]::Round($i.Length/1KB,1)) KB" }
$sw = Test-Path "d:\Projets\Flutter\Ngenou_Web\build\web\flutter_service_worker.js"
$lines += "service worker present: $sw"
$lines | Out-File $out -Encoding UTF8
