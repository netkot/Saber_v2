# Saber_v2 — рабочий проект светового меча

Ответвление от [GyverSaber](../GyverSaber) (AlexGyver). Перенесено сюда 2026-12-12, работа ведётся отсюда.
Исходный `GyverSaber/Saber_v2/Saber_v2.ino` (коммит `ea1913b "ver 2"`) оставлен в том репо как история.

## Состав папки

| Путь | Что это |
|---|---|
| `Saber_v2.ino` | скетч (на 2026-12-12 идентичен прошитому в плату) |
| `libraries/` | зафиксированные версии библиотек, см. `libraries/VERSIONS.txt` |
| `build.ps1` | воспроизводимая сборка + сверка SHA-256 с эталоном, `-Upload COM3` — залить |
| `firmware_backup/` | дамп flash и EEPROM с платы + инструкция по восстановлению |
| `build/` | артефакты сборки (в `.gitignore`) |

## Плата

- Клон Arduino Nano, USB-UART **CH340**, сейчас на **COM3**.
- **ATmega328P** (сигнатура `1E 95 0F`), загрузчик **Optiboot 115200** → FQBN `arduino:avr:nano:cpu=atmega328`
  (не «Old Bootloader»).
- Optiboot 4.4 не пишет EEPROM; при заливке через USB неиспользуемые страницы flash не стираются
  (поэтому в дампе после 0x6080 лежит мусор от прежней прошивки).

## Сборка и прошивка

```powershell
.\build.ps1               # собрать в .\build и сверить с эталоном
.\build.ps1 -Upload COM3  # собрать и залить
```

- Скрипт берёт arduino-cli из PATH или из Arduino IDE 2
  (`%LOCALAPPDATA%\Programs\Arduino IDE\resources\app\lib\backend\resources\arduino-cli.exe`),
  подставляет пустой `ARDUINO_DIRECTORIES_USER`, чтобы не подмешивались библиотеки sketchbook,
  и собирает только с `libraries/`.
- Эталон: `Saber_v2.ino.hex` SHA-256 `bd3bf7aa…cc34b191`, 24626 B flash, 1713 B RAM (83%, свободно 335 B).
  После правок скетча хэш, естественно, разойдётся — скрипт только предупреждает.
- **Arduino IDE для точной сборки не годится**: она берёт sketchbook `C:\Work\arduino\libraries`
  (FastLED 3.10.3, TMRpcm 1.3.7) → бинарник другой (24878 B). Влияют именно FastLED и TMRpcm;
  ядро arduino:avr 1.8.3 и 1.8.7 дают одинаковый результат.
- avrdude (если нужен напрямую):
  `%LOCALAPPDATA%\Arduino15\packages\arduino\tools\avrdude\8.0.0-arduino1\bin\avrdude.exe`,
  `-p atmega328p -c arduino -P COM3 -b 115200`.

## Как установлено, что прошивка = этот скетч

Дамп 2026-12-12 побайтно совпадает со сборкой `build.ps1` (0 отличий на 24626 B; дальше FF до 0x6080).
Оригинальный GyverSaber исключён: у него `DEBUG 1` и в flash есть строки «SABER ON», «MPU6050 OK»…, в дампе их нет.

## Железо и пины (из скетча)

| Пин | Назначение |
|---|---|
| D6 | DIN адресной ленты (WS2811/WS2812, `NUM_LEDS 58`) |
| D4 | кнопка `BTN_BLACK` (вкл/выкл удержанием, многократные нажатия) |
| D5 | кнопка `BTN_RED` (объявлена) |
| D2, D3 | энкодер «потенциометра» (`Encoder myEnc(2,3)`, `ENCODER_DO_NOT_USE_INTERRUPTS`) — выбор цвета |
| D7 | кнопка энкодера — `effect_mode` 0…10 (пока только счётчик, `setEffectMode()` закомментирован) |
| D9/D10 | звук через TMRpcm / toneAC |
| D10 | `BTN_LED` **и** `SD_ChipSelectPin` — один и тот же пин, стоит проверить |
| A0, A1 | «земли» SD и MPU6050 (питание модулей с пинов) |
| A6 | делитель АКБ R1=100k / R2=51k |
| A4/A5 | I2C MPU6050 |

Отличия от оригинального GyverSaber: энкодер для выбора цвета, кнопка энкодера, цвет жёстко
`nowColor = 2` (красный) при старте вместо чтения из EEPROM, `bzzz_flag = 0`, отключены
`batteryTick()` и `BATTERY_SAFE`, `DEBUG 0`, `NUM_LEDS 58`, яркость `BRIGHTNESS` 255.

## Заметки

- Звуки (`SK*.wav`, `SKS*.wav`, `SWL*.wav`, `SWS*.wav`, `ON/OFF/HUM.wav`) — на SD-карте,
  исходники в `../GyverSaber/SDsounds`.
- RAM почти исчерпана (335 B свободно) — при добавлении фич следить за глобальными переменными,
  строки отладки только через `F()`.
- Репозиторий git здесь пока не инициализирован.
