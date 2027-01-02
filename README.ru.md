[English](README.md) | [Español](README.es.md) | [中文](README.zh.md) | [Русский](README.ru.md) | [العربية](README.ar.md)

# Cheip OS на моём Xiaomi Redmi Note 9T (cannong)

Я портирую Cheip OS на свой Xiaomi Redmi Note 9T (`cannong`, MediaTek MT6853T).
Это мой открытый рабочий журнал: что я пробую, как отвечает телефон и чего
ещё не хватает. Основное ядро (mainline) уже загружается на телефоне до shell
initramfs. Драйверы mainline для панели J22 и подсветки LM36273 привязываются,
панель отвечает DCS, а `mediatek-drm` создаёт `fb0` (boot v13, 2026-12-31).
На v18 (прошит, ядро `#9`) MT6853 пропускает DSC0 и соединяет DITHER0 напрямую
с DSI0 для панелей без DSC: `FRAME_DONE` снова срабатывает, `commit wait
timed out` нет, и капитан видит терминал/консоль на белом фоне на физическом
экране. На v29 (2027-01-02) сенсорный драйвер FocalTech FT8720M (патч `0007`) загружает настоящую прошивку `focaltech_ft8720m.fw` (вне репозитория) в ОЗУ чипа, проходит обе проверки ECC и запускает приложение (chip id 0x87); касание экранной клавиатуры консоли работает на физическом экране; v30 сохраняет то же поведение (касание подтверждено и на физическом экране) и переводит диагностику драйвера на `dev_dbg`. Rootfs Cheip OS (H4) также загружается на телефоне из внутреннего `userdata` (`cheip-shell` 0.6.46, `postmarketos-ui-cheip`, `cheip-device-xiaomi-cannong` 0.1.0) только до экрана приветствия (`graphical.target`, `cheip-shell.service` активен) и доступен по SSH на `172.16.42.1`. На v32 (2027-01-02) сенсорный драйвер загружает прошивку внутри Cheip OS (`firmware started, chip id 87`), и касание работает в интерфейсе Cheip OS (подтверждено на физическом экране); остальные драйверы в Cheip OS ещё не работают. GPU, Wi-Fi, аудио, датчики, зарядка, модем и USB-данные пока отсутствуют.
- Cheip OS: https://github.com/cheipstudio-cmyk/cheip-os
- Мой форк: https://github.com/vicentolabs/cheip-os
- Открытый pull request (cannong, черновик): https://github.com/cheipstudio-cmyk/cheip-os/pull/634
- Соседний порт (realme Pad RMP2103, тот же подход): https://github.com/vicentolabs/realme-rmp2103-port
- Папка для pull request: `devices/xiaomi-cannong/`
- Сопровождающий: vicentolabs

Каждый раз, когда я публикую прогресс в pull request, я также обновляю
`devices/xiaomi-cannong/` в этом репозитории.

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

## Статус (2027-01-02)

| Этап | Состояние |
|---|---|
| Базовая линия Android: стоковая ROM, Magisk/root, ADB, сбор логов, стоковый дамп | **сделано и проверено** 2026-12-30 |
| Сборка mainline | ядро `7.3.0` (`mt6853-mainline/linux`, коммит `43bc14ae`), конфиг, DTS, initramfs и образы `boot` собраны на хосте |
| Тесты раздела `boot` | 32 образа собрано и проверено на телефоне (v1-v32); после каждой неудачной попытки я восстанавливал резервную копию стокового `boot` |
| v7 (последняя попытка, остановленная в LK) | AVB, overlay dtbo, проверки `/scp` и памяти проходят, `mblock_sanity_check:PASS`; LK застревает в `reserved_memory_conflict_check` |
| Запуск mainline (v8) | **ядро mainline загружается** `7.3.0-g8011896ca913-dirty` до shell `pecm30 # ` initramfs; консоль через USB serial gadget (CDC ACM, COM13), `ramoops`/pstore зарегистрирован через bootargs |
| Дисплей (v18) | Драйверы панели J22 и подсветки LM36273 привязываются: `J22 prepare`, `J22 init sequence done, err=0`, DCS power mode `0x9c`; `mediatek-drm` создаёт `fb0` (`mediatekdrmfb`, 1080x2340, stride 4352), `card1-DSI-1` в состоянии `connected`/`enabled`. v14 привёл non-DSC VDO timing MT6853 к GPL; v15 и v16 читали регистры LM36273 по I2C и проверили `0x0c=0x26`; v17 (ядро `#8`) использовал режим relay для DSC0, экран остался серым и появился `commit wait timed out`. v18 (прошит, ядро `#9`) пропускает DSC0 и соединяет DITHER0 напрямую с DSI0 (в обход SPR0): MMSYS `f10=1 f20=1 f2c=0 f30=1`, `DSC_CON=0x10` (только BYPASS), `DSI_INTSTA=0x80000790` без `BUFFER_UNDERRUN` и `INP_UNFINISH`, `FRAME_DONE` срабатывает снова после сброса, `commit wait timed out` нет. При белой заливке `fb0` и яркости 2047 капитан видит **терминал/консоль на белом фоне** на физическом экране |
| Сенсор (v29/v30) | Драйвер FocalTech FT8720M по SPI (патч `0007`) привязывается и создаёт `fts_ts` в `/dev/input/event3`. У чипа нет флеш-памяти, он стартует в режиме ROM: драйвер при каждой загрузке загружает `focaltech_ft8720m.fw` (180.224 B, копия `focaltech_ts_fw_xinli3th.bin`, вне репозитория) в PRAM/DRAM. v29: `fw loaded: 180224 bytes`, pram 63996, dram 4904, `ecc ok at 000000 len 63996: e656`, `ecc ok at 000000 len 4904: e785`, `firmware started, chip id 87`, `fw task done`; касание экранной клавиатуры работает на физическом экране. v30 сохраняет то же поведение, касание подтверждено и на физическом экране: диагностика переведена на `dev_dbg`, probe больше не читает чип и прошивку, исправлен текст Kconfig. Захваты в `capturas/v29-serial/`, `capturas/v29-touch/` и `capturas/v30-serial/` |
| Cheip OS (H4) | **загружается до экрана приветствия; на v32 касание работает внутри Cheip OS** (2027-01-02, фото пока нет): `cheip-shell-0.6.46-r0`, `postmarketos-ui-cheip-0.6.46-r0` и `cheip-device-xiaomi-cannong-0.1.0-r0` установлены во внутренний `userdata`; загружается до `graphical.target`, `cheip-shell.service` активен, SSH доступен на `user@172.16.42.1`. v32 (`boot-cheip-v32.img`, ядро v30): `FocalTech FT8720M touchscreen ready`, `firmware started, chip id 87` на 16,1 с, `fts_ts` в `/dev/input/event3`, IRQ 28 `fts_ts`; капитан подтверждает, что касание работает в Cheip OS на физическом экране. Остальные драйверы в Cheip OS ещё не работают. Захваты в `capturas/h4-rootfs/`, `capturas/h4-serial/`, `capturas/v31-cheip-serial/` и `capturas/v32-cheip-serial/` |
| GPU, Wi-Fi, Bluetooth, аудио, датчики, зарядка, модем, USB-данные... | ожидается |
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
- v11: первый порт драйверов панели J22 и подсветки LM36273. `lm36273-backlight 7-0011` привязывается (`LM36273 bias up, backlight at 2047/2047`), `mediatek-drm` привязывает DSI и создаёт `fb0: mediatekdrmfb` 1080x2340; `card1-DSI-1` в состоянии `connected`/`enabled`. В этой ревизии драйвера не было своих логов; физический результат не зафиксирован.
- v12: драйвер J22 печатает `J22 prepare`, `J22 init sequence done, err=0` и DCS power mode `0x9c`; `DSI_TXRX_CTRL=0x0001007C` (DIS_EOT включён). `fb0`/DRM активны (`plane[37]` с fbcon fb 1080x2340 pitch 4352, CRTC `active=1`), но счётчик IRQ DSI остаётся 9 в течение 2 с; заливки fb и яркость принимаются. Физический результат не зафиксирован.
- v13: единственное изменение ядра относительно v12: `DSI_TXRX_CTRL=0x0001003C` (DIS_EOT сброшен, EOT включён, как `MIPI_DSI_MODE_EOT_PACKET` в GPL). То же загрузка, панель отвечает, `fb0` и DRM активны; белая заливка `/dev/fb0` и яркость 2047 принимаются, DRM `enabled connected`. Капитан видит однородный серый экран без изображения и без изменения яркости.
- v14: прошит через fastboot (`product: cannong`); ядро `#7 SMP PREEMPT Thu Dec 31 17:30:25 CET 2026`. Новый патч `0005-drm-mediatek-mtk-dsi-mt6853-use-vendor-vdo-timing.patch`: для MT6853 без DSC горизонтальные байты выровнены по 4 без вычитания циклов D-PHY и `DSI_HSTX_CKL_WC` не перезаписывается, как в GPL MT6853. Захват подтверждает `HSA_WC=0x2C`, `HBP_WC=0x38`, `HFP_WC=0x14C`, `HSTX_CKL_WC=0x00010000`; белая заливка `fb0` и яркость 0/2047 принимаются, DRM `enabled connected`, смещение `enabled`. Капитан всё ещё видит **однородный серый экран без изображения**. Захват в `capturas/v14-serial/`, подробности в `experimentos.md`.
- v15: повторная прошивка v14 (ядро `#7`) с утилитами I2C в initramfs. При белом `fb0` капитан видит однородный серый при яркости 2047, 0 и снова 2047. `i2cget` читает LM36273 на i2c7@0x11: `REV=0x05`, `BC1=0x60`, `BC2=0xcd`, `BL_ENABLE=0x17`, `BIAS_CONF1=0x9e`, `BIAS_CONF2=0x11`, `VPOS/VNEG=0x1e`, `OPTION1=0x26`, `OPTION2=0x75`; яркость 2047 даёт `BB_LSB/MSB=0x01/0xf3`, яркость 0 даёт `0x00/0x00` и `BC2=0xcd`. В том захвате `fb0_blank=4`. Захват в `capturas/v15-lm36273/`, подробности в `experimentos.md`.
- v16: проверка `0x0c=0x26` (`i2cset -f -y 7 0x11 0x0c 0x26 b`) на v14 при яркости 2047 и 0, с белым `fb0` и `blank=0`. Регистр читается обратно как `0x26`, экран остаётся однородным серым при 2047, 0 и снова 2047. Логи Android из той же сессии дают те же значения LM36273, кроме `0x0c=0x26` и `BB_LSB/MSB=0x07/0xf0` при 2047. Захват в `capturas/v16-mainline-0c26/`, сравнение с Android в `experimentos.md`.
- v17: новый патч `0006-drm-mediatek-mtk-dsc-use-relay-mode-when-mt6853-panel-has-no-dsc.patch`: для `mt6853_dsc` без `dsc` (панель J22) `mtk_dsc_config()` пишет только `DSC_RELAY` (бит 5), а `mtk_dsc_start()` не пишет `DSC_EN`; путь PECM30 с DSC не меняется. Прошит через fastboot (ядро `#8`): `DSC_CON=0x00000030`, `DSC_SHADOW=0x40`, `DSI_INTSTA=0x80005790` (busy, `BUFFER_UNDERRUN`, `INP_UNFINISH`), `dmesg` теперь показывает `commit wait timed out` на DSI-1 и `sync_state() pending due to 14012000.dsc`. Белая заливка `fb0` и яркость 2047 принимаются, но капитан всё ещё видит **однородный серый экран без изображения**. Захват в `capturas/v17-dsc-relay/`, подробности в `experimentos.md`.
- v18: новый патч `0006-drm-mediatek-mt6853-route-non-dsc-panels-directly-dither-to-dsi.patch`, заменяет relay-патч v17 (изменение в `mtk_ddp_comp.c` отменено). Для панели без DSC на MT6853 `mtk_crtc_bypass_dsc()` в `mtk_crtc.c` пропускает DSC0 в `hw_init`/`hw_fini` и соединяет DITHER0 напрямую с DSI0, а в `mt6853-mmsys.h` добавлены прямые маршруты (DITHER0 -> в обход SPR0 -> DSI0: `0xf20=BIT(0)`, `0xf2c=0`, `0xf10=BIT(0)`, `0xf30=1`); PECM30 с DSC и MT8195 не меняются. Прошит через fastboot (ядро `#9`): `DSC_CON=0x10`, `DSI_INTSTA=0x80000790`, `FRAME_DONE` срабатывает снова после сброса, `commit wait timed out` нет; при белой заливке `fb0` и яркости 2047 капитан видит **терминал/консоль на белом фоне** на физическом экране. Захват в `capturas/v18-serial/`, подробности в `experimentos.md`.
- v19: новый патч `0007-input-focaltech-add-ft8720m-spi-driver.patch` (драйвер FocalTech FT8720M/FT8719 по SPI, читает `focaltech_ft8720m.fw`, pram 63996 B и dram 4904 B); `build.sh` применяет `0001`-`0007`, а DTS добавляет тайминги CS, `vdd-supply = <&mt6360_ldo2>` и LDO2 `VTP` 2.8 V always-on. Прошит через fastboot (ядро `#10`): драйвер привязывается и создаёт `fts_ts` в `/dev/input/event3`, ROM bootloader отвечает (`0x87 0x20`), но без прошивки chip id равен `0xef` и событий нет. Захват в `capturas/v19-tactil/`, подробности в `experimentos.md`.
- v20: то же ядро `#10` и `Image-v19.gz`; initramfs v20 с `lib/firmware/focaltech_ft8720m.fw` (180.224 B, копия `focaltech_ts_fw_xinli3th.bin`, вне репозитория). Прошит через fastboot: прошивка загружается (`fw loaded: 180224 bytes`, pram 63996, dram 4904, ECC OK, `firmware started, chip id 87`, `fw task done`), и при касании и свайпе события приходят через `/dev/input/event3`. Захват в `capturas/v20-tactil/`, подробности в `reportes/2027-01-02-tactil.md`.
- v21: ревизия сенсорного драйвера с трассировкой состояния SPI: запись в `0x55` возвращает состояние `03`, все чтения возвращают `0b`, boot id `00 00`, поэтому probe завершается ошибкой (`-ENODEV: FocalTech FT8720M not found`), а `spi4.0` остаётся без драйвера. Захват в `capturas/v21-serial/`.
- v22: больше трассировки передач (скорость, tx, rx); те же пустые чтения и та же `-ENODEV`. Захват в `capturas/v22-serial/`.
- v23: драйвер определяет чип через ROM bootloader (`boot id 87 20`), но регистры приложения по-прежнему читаются как `0xef`, и probe ждёт до `-ETIMEDOUT: touch firmware did not start` (probe -110). Захват в `capturas/v23-serial/`.
- v24: probe больше не требует запуска прошивки: драйвер привязывается, создаёт `fts_ts` в `/dev/input/event3` с `firmware 0xef`, событий нет. Захват в `capturas/v24-serial/`.
- v25: в драйвер добавлена загрузка прошивки в ОЗУ через ROM bootloader (PRAM/DRAM с ECC) с чтением `focaltech_ft8720m.fw`, а в конфиге появились `CONFIG_EXTRA_FIRMWARE="focaltech_ft8720m.fw"` и файл-образец; в захвате только debug shell postmarketOS с пустым pstore. Захват в `capturas/v25-pstore/`.
- v26 / v26b: задача прошивки через 15 с не находит файл (`Direct firmware load for focaltech_ft8720m.fw failed with error -2`). Захват в `capturas/v26b-serial/`.
- v27: образец прошивки (131.072 B) добавлен в initramfs: он загружается (`fw loaded: 131072 bytes`, pram 123464, dram 16022), но ECC не совпадает (`host ffa9 tp 16ea`), загрузка завершается ошибкой -5. Захват в `capturas/v27-serial/`.
- v28: проверки ECC на меньших блоках образца почти везде дают `DIFF`; загрузка завершается ошибкой -5. Захват в `capturas/v28-serial/`.
- v29: настоящая прошивка `focaltech_ft8720m.fw` (180.224 B, копия `focaltech_ts_fw_xinli3th.bin`, вне репозитория): `fw loaded: 180224 bytes`, pram 63996, dram 4904, ECC OK (`e656`, `e785`), `firmware started, chip id 87`, `fw task done`; касание экранной клавиатуры работает на физическом экране. Захваты в `capturas/v29-serial/` и `capturas/v29-touch/`.
- v30: поведение как в v29 (касание подтверждено на физическом экране); только диагностика драйвера переведена на `dev_dbg`, probe больше не читает чип и прошивку, исправлен текст Kconfig. Прошит через fastboot (ядро `#11`): `FocalTech FT8720M touchscreen ready`, `firmware started, chip id 87` на 16,1 с, `fts_ts` в `/dev/input/event3` и IRQ 28 `fts_ts`. Захват в `capturas/v30-serial/`.
- v31: загрузка Cheip OS с ядром v30 (`boot-cheip-v31.img`, sha256 `2b566b713d2b1893a8a732dde372b685f08e3f000035800dbfb27c8b2034856e`): systemd доходит до `graphical.target` с активным `cheip-shell.service`, но сенсорный драйвер запрашивает `focaltech_ft8720m.fw` на 15,8 с, до монтирования rootfs. Initramfs pmOS при старте задаёт `firmware_class.path=/lib/firmware/postmarketos`, а ожидание `pmos.debug-shell` задерживает монтирование rootfs, поэтому запрос завершается ошибкой `-2`. Захват в `capturas/v31-cheip-serial/`.
- v32: то же ядро и DTB, что в v31; единственное изменение - initramfs с `focaltech_ft8720m.fw` в `/lib/firmware/postmarketos/` (в rootfs он тоже есть в `/usr/lib/firmware/postmarketos/`). `boot-cheip-v32.img` sha256 `7d282fa999db47f02a299c842edd74fe7839e7684f88a8d3022f1e42288c3b2d`. Внутри Cheip OS: `FocalTech FT8720M touchscreen ready`, `firmware started, chip id 87` на 16,1 с, `fts_ts` в `/dev/input/event3`, IRQ 28 `fts_ts` (счётчик от 3 до 18 после касаний); капитан подтверждает, что касание работает в Cheip OS на физическом экране. Захват в `capturas/v32-cheip-serial/`.

Образы `boot` здесь не распространяются. Снимки, образы и резервные копии
хранятся локально и игнорируются git.

## Куда смотреть

- [docs/INVESTIGACION.md](docs/INVESTIGACION.md): собранные источники и что даёт каждый.
- [docs/PLAN.md](docs/PLAN.md): этапы порта и измеримый критерий каждой попытки.
- [docs/BUCLE.md](docs/BUCLE.md): цикл Android+Magisk -> сборка -> fastboot -> логи.
- [docs/HARDWARE-cannong.md](docs/HARDWARE-cannong.md): карточка железа с доказательствами.
- [docs/DRIVERS-cannong.md](docs/DRIVERS-cannong.md): матрица драйверов (стоковый 4.14 против mt6853-mainline).
- [experimentos.md](experimentos.md): попытки v1-v32, причина отказа и доказательства каждой.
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
- `bash tools/construir-boot.sh <salida.img>`: собирает образ boot на хосте (таблица DT, stub-узлы dtbo, AVB footer из стокового `boot.img`). Использовался для v1-v32.
- `tools/captura-v14-serial.sh` и `tools/captura-lm36273-i2c.sh`: скрипты shell, вставленные через COM13 для захватов v14-v17 (белая заливка fb0, яркость, регистры DSI и LM36273).
- `bash tools/probar-boot.sh <imagen.img> --si`: черновик, не запускался (пишет в `boot`: только капитан и с одобрения).
- `bash devices/xiaomi-cannong/build.sh`: воспроизводит закреплённое ядро, initramfs и `boot-mainline.img` на хосте.

## Структура

| Путь | Содержимое |
|---|---|
| `README*.md` | Этот файл на английском, испанском, китайском, русском и арабском |
| `devices/xiaomi-cannong/` | Папка для pull request в cheip-os |
| `devices/xiaomi-cannong/kernel/` | DTS, конфиг, патчи `0001-...` - `0007-...` и заметки по ядру |
| `devices/xiaomi-cannong/build.sh` | Воспроизводимая сборка на хосте |
| `docs/` | Исследование, план, цикл, железо и драйверы |
| `reportes/` | Записи о работе |
| `tools/` | Скрипты чтения и сборки образа boot |

## Лицензия

GPL-3.0-or-later, как и Cheip OS. См. [LICENSE](LICENSE).
