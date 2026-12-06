$dest = "d:\Projets\Flutter\Ngenou_Web\assets\fonts"

Invoke-WebRequest "https://fonts.gstatic.com/s/manrope/v23/xn7_YHE41ni1AdIRqAuZuw1Bx9mbZk79FO_F.ttf" -OutFile "$dest\Manrope-Regular.ttf" -UseBasicParsing -TimeoutSec 30
Write-Host "Manrope-Regular done"

Invoke-WebRequest "https://fonts.gstatic.com/s/manrope/v23/xn7_YHE41ni1AdIRqAuZuw1Bx9mbZk7PFO_F.ttf" -OutFile "$dest\Manrope-Medium.ttf" -UseBasicParsing -TimeoutSec 30
Write-Host "Manrope-Medium done"

Invoke-WebRequest "https://fonts.gstatic.com/s/manrope/v23/xn7_YHE41ni1AdIRqAuZuw1Bx9mbZk4jE-_F.ttf" -OutFile "$dest\Manrope-SemiBold.ttf" -UseBasicParsing -TimeoutSec 30
Write-Host "Manrope-SemiBold done"

Invoke-WebRequest "https://fonts.gstatic.com/s/manrope/v23/xn7_YHE41ni1AdIRqAuZuw1Bx9mbZk4aE-_F.ttf" -OutFile "$dest\Manrope-Bold.ttf" -UseBasicParsing -TimeoutSec 30
Write-Host "Manrope-Bold done"

Invoke-WebRequest "https://fonts.gstatic.com/s/manrope/v23/xn7_YHE41ni1AdIRqAuZuw1Bx9mbZk59E-_F.ttf" -OutFile "$dest\Manrope-ExtraBold.ttf" -UseBasicParsing -TimeoutSec 30
Write-Host "Manrope-ExtraBold done"

Invoke-WebRequest "https://fonts.gstatic.com/s/fraunces/v38/6NUh8FyLNQOQZAnv9bYEvDiIdE9Ea92uemAk_WBq8U_9v0c2Wa0K7iN7hzFUPJH58nib1603gg7S2nfgRYIchRujDg.ttf" -OutFile "$dest\Fraunces-Medium.ttf" -UseBasicParsing -TimeoutSec 30
Write-Host "Fraunces-Medium done"

Invoke-WebRequest "https://fonts.gstatic.com/s/fraunces/v38/6NUh8FyLNQOQZAnv9bYEvDiIdE9Ea92uemAk_WBq8U_9v0c2Wa0K7iN7hzFUPJH58nib1603gg7S2nfgRYIcaRyjDg.ttf" -OutFile "$dest\Fraunces-SemiBold.ttf" -UseBasicParsing -TimeoutSec 30
Write-Host "Fraunces-SemiBold done"

Invoke-WebRequest "https://fonts.gstatic.com/s/fraunces/v38/6NUh8FyLNQOQZAnv9bYEvDiIdE9Ea92uemAk_WBq8U_9v0c2Wa0K7iN7hzFUPJH58nib1603gg7S2nfgRYIcUByjDg.ttf" -OutFile "$dest\Fraunces-Bold.ttf" -UseBasicParsing -TimeoutSec 30
Write-Host "Fraunces-Bold done"

Write-Host "Toutes les polices telechargees."
