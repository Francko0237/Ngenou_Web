# =============================================================================
# optimize_images.ps1
# Script d'optimisation des images pour Ngenou Web
#
# Prérequis : installer cwebp et optipng
#   winget install Google.WebPCodec        # pour cwebp
#   winget install jmake.OptiPNG           # pour optipng
#   ou via Chocolatey : choco install webp optipng
#
# Usage : .\scripts\optimize_images.ps1
# =============================================================================

$Root = Split-Path -Parent $PSScriptRoot
$AssetsDir = Join-Path $Root "assets"
$WebIconsDir = Join-Path $Root "web\icons"
$WebDir = Join-Path $Root "web"

Write-Host "=== Optimisation des images Ngenou ===" -ForegroundColor Cyan

# --- 1. Vérifier les outils ---
$cwebp = Get-Command cwebp -ErrorAction SilentlyContinue
$optipng = Get-Command optipng -ErrorAction SilentlyContinue

if (-not $cwebp) {
    Write-Host "ERREUR : cwebp non trouvé." -ForegroundColor Red
    Write-Host "Installe-le : winget install Google.WebPCodec" -ForegroundColor Yellow
    Write-Host "Ou via Chocolatey : choco install webp" -ForegroundColor Yellow
}

if (-not $optipng) {
    Write-Host "ERREUR : optipng non trouvé." -ForegroundColor Red
    Write-Host "Installe-le : winget install jmake.OptiPNG" -ForegroundColor Yellow
    Write-Host "Ou via Chocolatey : choco install optipng" -ForegroundColor Yellow
}

if (-not $cwebp -or -not $optipng) {
    Write-Host ""
    Write-Host "Lance le script une fois les outils installés." -ForegroundColor Yellow
    exit 1
}

# --- 2. Optipng sur les screenshots (réduction sans perte) ---
Write-Host ""
Write-Host "--- Compression PNG sans perte (screenshots) ---" -ForegroundColor Green
$screenshots = Get-ChildItem -Path (Join-Path $AssetsDir "screenshots") -Filter "*.png"
foreach ($img in $screenshots) {
    $before = [math]::Round($img.Length / 1KB, 1)
    & optipng -o5 -quiet $img.FullName
    $after = [math]::Round((Get-Item $img.FullName).Length / 1KB, 1)
    $saved = $before - $after
    Write-Host "  $($img.Name): $before KB → $after KB (économie: $saved KB)"
}

# --- 3. Recompresser logo.png et logo_full.png ---
Write-Host ""
Write-Host "--- Compression PNG sans perte (logos) ---" -ForegroundColor Green
$logos = @("logo.png", "logo_full.png")
foreach ($name in $logos) {
    $path = Join-Path $AssetsDir "images\$name"
    if (Test-Path $path) {
        $before = [math]::Round((Get-Item $path).Length / 1KB, 1)
        & optipng -o5 -quiet $path
        $after = [math]::Round((Get-Item $path).Length / 1KB, 1)
        Write-Host "  $name: $before KB → $after KB"
    }
}

# --- 4. Recompresser les icônes web ---
Write-Host ""
Write-Host "--- Compression PNG sans perte (icônes web) ---" -ForegroundColor Green
# favicon.png — devrait faire < 10 Ko pour une icône 32x32
$faviconPath = Join-Path $WebDir "favicon.png"
if (Test-Path $faviconPath) {
    $before = [math]::Round((Get-Item $faviconPath).Length / 1KB, 1)
    & optipng -o5 -quiet $faviconPath
    $after = [math]::Round((Get-Item $faviconPath).Length / 1KB, 1)
    Write-Host "  favicon.png: $before KB → $after KB"
    if ($after -gt 50) {
        Write-Host "  ATTENTION : favicon.png fait encore $after KB. Un favicon devrait faire < 10 Ko." -ForegroundColor Yellow
        Write-Host "  Redimensionne favicon.png à 32x32 pixels avec Paint ou GIMP." -ForegroundColor Yellow
    }
}

$icons = Get-ChildItem -Path $WebIconsDir -Filter "*.png"
foreach ($icon in $icons) {
    $before = [math]::Round($icon.Length / 1KB, 1)
    & optipng -o5 -quiet $icon.FullName
    $after = [math]::Round((Get-Item $icon.FullName).Length / 1KB, 1)
    Write-Host "  $($icon.Name): $before KB → $after KB"
}

# --- 5. Résumé ---
Write-Host ""
Write-Host "=== Optimisation terminée ===" -ForegroundColor Cyan
Write-Host "Lance maintenant : flutter build web --release --web-renderer canvaskit" -ForegroundColor Yellow
Write-Host ""
Write-Host "RAPPEL — Pour le favicon (325 Ko est beaucoup trop grand) :" -ForegroundColor Magenta
Write-Host "  1. Ouvre web/favicon.png dans Paint / GIMP / Photoshop" -ForegroundColor Magenta
Write-Host "  2. Redimensionne à 32x32 pixels" -ForegroundColor Magenta
Write-Host "  3. Enregistre en PNG optimisé (< 5 Ko)" -ForegroundColor Magenta
Write-Host "  4. Fais la même chose pour web/icons/Icon-192.png (redimensionne à 192x192)" -ForegroundColor Magenta
Write-Host "  5. Et web/icons/Icon-512.png (redimensionne à 512x512)" -ForegroundColor Magenta
