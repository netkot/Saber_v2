Бэкап прошивки платы с COM3 (CH340, ATmega328P, Optiboot 115200), снят 2026-12-12 16:15.
На плате был GyverSaber (в прошивке имена SK*.wav, SKS*.wav, SWL*.wav, SWS*.wav).

ПРОВЕРЕНО: прошивка = Saber_v2/Saber_v2.ino (коммит ea1913b), байт в байт (24626 B), если собирать с:
  arduino:avr (1.8.3 или 1.8.7), плата Nano ATmega328P, FastLED 3.6.0, TMRpcm из GyverSaber/libraries/TMRpcm-master,
  Encoder 1.4.4, SD 1.2.4, I2Cdev/MPU6050/toneAC.
  С FastLED 3.10.3 / TMRpcm 1.3.7 из C:\Work\arduino\libraries бинарник получается другой.
Байты дампа 0x6080–0x649E — остаток предыдущей прошивки (загрузчик не стирает неиспользуемые страницы).

flash_2026-12-12_1615.hex  — вся flash 32 КБ (скетч ~25.7 КБ + загрузчик), сверена с платой: 32768 bytes verified
eeprom_2026-12-12_1615.hex — EEPROM 1 КБ

Восстановление скетча (PowerShell, порт поправить при необходимости):

$ad = "$env:LOCALAPPDATA\Arduino15\packages\arduino\tools\avrdude\8.0.0-arduino1\bin\avrdude.exe"
$cf = "$env:LOCALAPPDATA\Arduino15\packages\arduino\tools\avrdude\8.0.0-arduino1\etc\avrdude.conf"
& $ad -C $cf -p atmega328p -c arduino -P COM3 -b 115200 -U flash:w:flash_2026-12-12_1615.hex:i

Загрузчик себя не перезаписывает, область загрузчика в hex просто игнорируется/сверяется.
EEPROM через Optiboot 4.4 не пишется — при необходимости восстановить его можно только через ISP-программатор
(-c usbasp и т.п., тогда же можно и -U eeprom:w:eeprom_2026-12-12_1615.hex:i).
