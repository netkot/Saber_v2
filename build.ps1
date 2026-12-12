# Воспроизводимая сборка Saber_v2 с зафиксированными библиотеками из .\libraries
# (не зависит от библиотек sketchbook и Arduino IDE).
#
#   .\build.ps1                 - собрать в .\build и сверить с эталоном
#   .\build.ps1 -Upload COM3    - собрать и залить на плату (Nano, Optiboot 115200)
#
# Зафиксированный набор (см. libraries\VERSIONS.txt):
#   FastLED 3.6.0, TMRpcm (GyverSaber fork, v1.0), Encoder 1.4.4, SD 1.2.4, I2Cdev, MPU6050, toneAC
# Ядро: arduino:avr 1.8.x (проверено 1.8.3 и 1.8.7 - результат одинаковый).

param(
    [string]$Upload = ""
)
$ErrorActionPreference = "Stop"

# SHA-256 Saber_v2.ino.hex, совпадающего байт в байт с прошивкой на плате (дамп 2026-12-12)
$ExpectedSha256 = "bd3bf7aae7b333d33dd191bf5eab124a4fe9fd88d925fa7e83716793cc34b191"
$Fqbn = "arduino:avr:nano:cpu=atmega328"

$sketch = $PSScriptRoot
$libs   = Join-Path $sketch "libraries"
$out    = Join-Path $sketch "build"

$cli = (Get-Command arduino-cli -ErrorAction SilentlyContinue).Source
if (-not $cli) { $cli = "$env:LOCALAPPDATA\Programs\Arduino IDE\resources\app\lib\backend\resources\arduino-cli.exe" }
if (-not (Test-Path $cli)) { throw "arduino-cli не найден (ни в PATH, ни в Arduino IDE 2)" }

# Пустой user-каталог, чтобы библиотеки из sketchbook не подмешивались
$isolatedUser = Join-Path $env:TEMP "saber_v2_isolated_user"
New-Item -ItemType Directory -Force $isolatedUser | Out-Null
$env:ARDUINO_DIRECTORIES_USER = $isolatedUser

$cliArgs = @("compile", "-b", $Fqbn, "--libraries", $libs, "--output-dir", $out, "--warnings", "none")
# SD передаём явно, чтобы не подхватилась встроенная SD другой версии
$cliArgs += @("--library", (Join-Path $libs "SD"))
$cliArgs += $sketch

# arduino-cli пишет предупреждение «Недостаточно памяти» в stderr; в Windows PowerShell 5.1 при
# ErrorActionPreference=Stop это прерывает скрипт, поэтому успех определяем только по коду выхода
$ErrorActionPreference = "Continue"
& $cli @cliArgs
$ErrorActionPreference = "Stop"
if ($LASTEXITCODE -ne 0) { throw "Сборка не удалась" }

$hex = Join-Path $out "Saber_v2.ino.hex"
$sha = (Get-FileHash $hex -Algorithm SHA256).Hash.ToLower()
if ($sha -eq $ExpectedSha256) {
    Write-Host "OK: сборка совпадает с эталонной прошивкой ($sha)" -ForegroundColor Green
} else {
    Write-Host "ВНИМАНИЕ: хэш отличается от эталона.`n  получен: $sha`n  эталон:  $ExpectedSha256" -ForegroundColor Yellow
    Write-Host "Это нормально, если менялся Saber_v2.ino; иначе проверьте версии ядра/библиотек."
}

if ($Upload) {
    & $cli upload -b $Fqbn -p $Upload --input-dir $out $sketch
    if ($LASTEXITCODE -ne 0) { throw "Заливка не удалась" }
}
