[English](README.md) | [Español](README.es.md) | [中文](README.zh.md) | [Русский](README.ru.md) | [العربية](README.ar.md)

# Cheip OS на моём Xiaomi Redmi Note 9T (cannong)

Я портирую Cheip OS на свой Xiaomi Redmi Note 9T (`cannong`, MediaTek MT6853T).
Это мой открытый рабочий журнал: что я пробую, как отвечает телефон и чего
ещё не хватает. Основное ядро (mainline) уже загружается на телефоне до shell
initramfs; `simpledrm` создаёт `fb0`/fbcon, а регуляторы смещения панели остаются
включёнными (boot v10, 2026-12-31), но физический экран по-прежнему чёрный, потому
что в mainline нет драйвера панели J22 и её подсветки FT8720M; Wi-Fi, USB-сеть и
сам Cheip OS пока отсутствуют.

- Cheip OS: https://github.com/cheipstudio-cmyk/cheip-os
- Мой форк: https://github.com/vicentolabs/cheip-os
- Соседний порт (realme Pad RMP2103, тот же подход): https://github.com/vicentolabs/realme-rmp2103-port
- Папка для pull request: `devices/xiaomi-cannong/`
- Сопровождающий: vicentolabs

## Телефон

| | |
|---|---|
| Модель | Xiaomi Redmi Note 9T (`M2007J22G`) |
| Кодовое имя | `cannong` (у Redmi Note 9 5G - `cannon`) |
| SoC | MediaTek MT6853T (семейство Dimensity 700/720); стоковый DT: `mediatek,MT6853` |
| CPU / GPU | 2x Cortex-A76 + 6x Cortex-A55 / Mali-G57 MC2 (в mainline - Panfrost) |
| ОЗУ / память | 4 ГБ / 64-128 ГБ UFS (UFSHCI `11270000.ufshci`) |
| Экран | 6,53" 1080 x 2340, 60 Гц; `LCM_name=dsi_vdo_j22_43_03_0c_lcm_drv` (панель "J22") |
| Сенсор | FocalTech `fts` на SPI4 (`11018000.spi4`), `/dev/input/event2`; кнопки `mtk-kpd` (`event1`) |
| PMIC / зарядка | MT6359 + суб-PMIC MT6360 (`mt6360_pmu_chg`), топливомер MT6359 |
| Wi-Fi / BT | MediaTek MT6631 (Wi-Fi, `soc2_0`) + connac1x (BT) |
| Камеры / датчики | 5 камер в HAL; bmi220 (акселерометр/гироскоп), akm09918 (магнитометр), MTK датчик света/приближения |
| Стоковый Android | MIUI 14 Global `V14.0.4.0.SJEMIXM`, Android 12, ядро 4.14.186 |
| Загрузчик | LK разблокирован (`unlocked: yes`, verified boot orange), Magisk 31.1 на `boot` |

Дампы и вендорские блобы лежат **вне репозитория**, в
`D:\Documentos\CheipOS\Xiaomi Redmi Note 9T\cannong-dump\`. Сводка с
доказательствами - в [docs/HARDWARE-cannong.md](docs/HARDWARE-cannong.md).

## Статус (2026-12-31)

| Этап | Состояние |
|---|---|
| Базовая линия Android: стоковая ROM, Magisk/root, ADB, сбор логов, стоковый дамп | **сделано и проверено** 2026-12-30 |
| Сборка mainline | ядро `7.3.0` (`mt6853-mainline/linux`, коммит `43bc14ae`), конфиг, DTS, initramfs и образы `boot` собраны на хосте |
| Тесты раздела `boot` | 10 образов проверено на телефоне (v1-v10); после каждой неудачной попытки я восстанавливал резервную копию стокового `boot` |
| v7 (последняя попытка, остановленная в LK) | AVB, overlay dtbo, проверки `/scp` и памяти проходят, `mblock_sanity_check:PASS`; LK застревает в `reserved_memory_conflict_check` |
| Запуск mainline (v8) | **ядро mainline загружается** `7.3.0-g8011896ca913-dirty` до shell `pecm30 # ` initramfs; консоль через USB serial gadget (CDC ACM, COM13), `ramoops`/pstore зарегистрирован через bootargs |
| Дисплей (v10) | `simpledrm` привязывается к framebuffer, который резервирует LK (`0x7be80000/0x1d80000`, `map non-reusable`), и создаёт `fb0`/`fbcon` 135x146 и `/dev/dri/card0`; `regulator-always-on` удерживает `panel-bias-positive`/`panel-bias-negative` в `state=enabled` (проверено на 46 с и на 4 мин uptime), но физический экран полностью чёрный, а `/sys/class/backlight` пуст: в mainline нет драйвера панели `j22_43_03_0c,vdo` (`mediatek-drm` не привязывает `dsi@14013000`) и нет драйвера подсветки |
| rootfs, дисплей, сенсор, GPU, Wi-Fi, USB-сеть, shell Cheip... | ожидается |

Журнал, по одной строке на попытку, - [experimentos.md](experimentos.md). Коротко:

- v1 и v2: первые образы, сырой FDT в поле `dtb` и без AVB footer; ADB не вернулся, а снятый pstore был только от стокового Android.
- v3: таблица DT; LK читает таблицу, но AVB отклоняет образ (нет AVB footer, `avb_ret = 6`).
- v4: добавлены AVB footer и стоковый vbmeta; AVB проходит, но LK не может создать `/firmware`, потому что в FDT нет свободного промежутка.
- v5: добавлены промежуток и перенос strings; overlay dtbo падает, потому что в DTB нет `/__symbols__`.
- v6: сгенерированы 62 stub-узла и `__symbols__`; overlay проходит, и LK останавливается на `mt_boot.c:1120`, потому что нет узла `mediatek,scp`.
- v7: добавлены отключённый stub `scp` и узел `zone-movable-cma-memory`; эти проверки проходят, `mblock_sanity_check:PASS`, после чего LK бесконечно застревает на `reserved_memory_conflict_check:1707 failed i:6 0:1:1:1`.
- v8: из DTS убраны все узлы `/reserved-memory`, которые внедряет сам LK (он добавляет их как `mblock-<n>-<name>` после своей проверки), а `ramoops.*` передаётся через bootargs. Телефон определяется как USB CDC ACM + ECM gadget, shell initramfs отвечает на COM13, в логе ядра видны 32 узла `mblock-*` от LK, зарегистрированный `ramoops`/pstore и работающий UFS. Для Wi-Fi всё ещё нет прошивки (`mediatek/mt6853/soc2_0_ram_mcu_3c_1_hdr.bin`).
- v9: одно изменение в `drivers/gpu/drm/sysfb/simpledrm.c`: если framebuffer попадает в `System RAM` (LK резервирует его `map non-reusable`, без `no-map`, поэтому он в линейном отображении), используется `devm_memremap(..., MEMREMAP_WB)` + `iosys_map_set_vaddr` вместо `devm_ioremap_wc`, который arm64 не разрешает для RAM. `simpledrm` привязывается, `fb0`/`fbcon` (1080x2340, 135x146) и `/dev/dri/card0` существуют; физический экран ещё предстоит подтвердить, потому что на 31,7 с ядро отключает `panel-bias-positive`/`panel-bias-negative` (регуляторы без потребителя, так как нет драйвера панели J22).
- v10: одно изменение в DTS: `regulator-always-on` для `panel_pos` (GPIO137, VSP) и `panel_neg` (GPIO138, VSN). Оба регулятора смещения остаются в `state=enabled` после 31,7 с (момента, когда v9 их отключал) и как минимум до 4 минут uptime; `simpledrm`, `fb0` и `fbcon` работают как в v9, без ошибок. Физический экран по-прежнему полностью чёрный, а `/sys/class/backlight` пуст: отключение смещения было не единственной причиной, потому что в mainline нет ни драйвера панели J22 (`j22_43_03_0c,vdo`; `mediatek-drm` только печатает component match и так и не привязывает `dsi@14013000`), ни драйвера подсветки FT8720M.

Образы `boot` здесь не распространяются. Снимки, образы и резервные копии
хранятся локально и игнорируются git.

## Куда смотреть

- [docs/INVESTIGACION.md](docs/INVESTIGACION.md): собранные источники и что даёт каждый.
- [docs/PLAN.md](docs/PLAN.md): этапы порта и измеримый критерий каждой попытки.
- [docs/BUCLE.md](docs/BUCLE.md): цикл Android+Magisk -> сборка -> fastboot -> логи.
- [docs/HARDWARE-cannong.md](docs/HARDWARE-cannong.md): карточка железа с доказательствами.
- [docs/DRIVERS-cannong.md](docs/DRIVERS-cannong.md): матрица драйверов (стоковый 4.14 против mt6853-mainline).
- [experimentos.md](experimentos.md): попытки v1-v10, причина отказа и доказательства каждой.
- [devices/xiaomi-cannong/](devices/xiaomi-cannong/): папка для pull request в cheip-os.
- [reportes/](reportes/): записи о работе (начните с [2026-12-30-kernel.md](reportes/2026-12-30-kernel.md)).
- [docs/PROMPT-DOCUMENTACION.md](docs/PROMPT-DOCUMENTACION.md): шаблон документации cannong, включая то, чего не должно быть в этом открытом репозитории.

## Ядро

Основное ядро из https://github.com/mt6853-mainline/linux, закреплено на коммите
`43bc14ae190f2fc181113e4f1fd594b937bb24f9` (ветка `pecm30-v7.3`). sha512
тарбола этого коммита:
`52fd3688577634c16d9f58a698852a0e91f737ee7649519f4a15e3fd642a93cd1377ba5d17aa1a34889ee775a6655c89e56684949e213dafbaa2127670bb90ce`.
`devices/xiaomi-cannong/build.sh` проверяет его перед сборкой; подробности - в
[devices/xiaomi-cannong/kernel/README.md](devices/xiaomi-cannong/kernel/README.md).

## Инструменты

- Только чтение, проверено на телефоне: `bash tools/estado.sh`, `bash tools/leer-pstore.sh`, `bash tools/capturar-logs.sh`.
- `bash tools/construir-boot.sh <salida.img>`: собирает образ boot на хосте (таблица DT, stub-узлы dtbo, AVB footer из стокового `boot.img`). Использовался для v1-v10.
- `bash tools/probar-boot.sh <imagen.img> --si`: черновик, не запускался (пишет в `boot`: только капитан и с одобрения).
- `bash devices/xiaomi-cannong/build.sh`: воспроизводит закреплённое ядро, initramfs и `boot-mainline.img` на хосте.

## Структура

| Путь | Содержимое |
|---|---|
| `README*.md` | Этот файл на английском, испанском, китайском, русском и арабском |
| `devices/xiaomi-cannong/` | Папка для pull request в cheip-os |
| `devices/xiaomi-cannong/kernel/` | DTS, конфиг, патчи `0001-...patch` и `0002-...patch` и заметки по ядру |
| `devices/xiaomi-cannong/build.sh` | Воспроизводимая сборка на хосте |
| `docs/` | Исследование, план, цикл, железо и драйверы |
| `reportes/` | Записи о работе |
| `tools/` | Скрипты чтения и сборки образа boot |

## Лицензия

GPL-3.0-or-later, как и Cheip OS. См. [LICENSE](LICENSE).
