[English](README.md) | [Español](README.es.md) | [中文](README.zh.md) | [Русский](README.ru.md) | [العربية](README.ar.md)

# Cheip OS en mi Xiaomi Redmi Note 9T (cannong)

Estoy portando Cheip OS a mi Xiaomi Redmi Note 9T (`cannong`, MediaTek MT6853T).
Este es mi cuaderno de trabajo publico: lo que pruebo, lo que responde el
telefono y lo que sigue faltando. El kernel mainline ya arranca en el telefono
hasta la shell del initramfs. Los drivers mainline del panel J22 y del backlight
LM36273 enlazan, el panel responde DCS y `mediatek-drm` crea `fb0` (boot v13,
2026-12-31). En v18 (flasheado, kernel `#9`) MT6853 salta DSC0 y enlaza DITHER0
directamente con DSI0 para paneles sin DSC: `FRAME_DONE` se vuelve a activar,
no hay `commit wait timed out` y el capitan ve la terminal/consola con fondo
blanco en la pantalla fisica. En v29 (2027-01-02) el driver tactil FocalTech FT8720M (parche `0007`) sube el firmware real `focaltech_ft8720m.fw` (fuera del repo) a la RAM del chip, pasa los dos ECC y arranca la aplicacion (chip id 0x87); al tocar el teclado en pantalla de la consola el tactil responde en la pantalla fisica, y v30 mantiene el mismo comportamiento (tactil confirmado tambien en la pantalla fisica) y mueve los diagnosticos del driver a `dev_dbg`. El rootfs de Cheip OS (H4) tambien arranca en el telefono desde `userdata` interno (`cheip-shell` 0.6.46, `postmarketos-ui-cheip`, `cheip-device-xiaomi-cannong` 0.1.0) solo hasta la pantalla de bienvenida (`graphical.target` con `cheip-shell.service` activo) y responde por SSH en `172.16.42.1`. En v32 (2027-01-02) el driver tactil carga el firmware dentro de Cheip OS (`firmware started, chip id 87`) y el tactil responde en la interfaz de Cheip OS (confirmado en la pantalla fisica); el resto de drivers no funcionan todavia en Cheip OS. GPU, Wi-Fi, audio, sensores, carga, modem y datos USB siguen pendientes.
- Cheip OS: https://github.com/cheipstudio-cmyk/cheip-os
- Mi fork: https://github.com/vicentolabs/cheip-os
- Pull request abierta (cannong, borrador): https://github.com/cheipstudio-cmyk/cheip-os/pull/634
- Port hermano (realme Pad RMP2103, misma forma de trabajar): https://github.com/vicentolabs/realme-rmp2103-port
- Carpeta para la pull request: `devices/xiaomi-cannong/`
- Mantenedor: vicentolabs

Cada vez que publico un avance en la pull request actualizo también
`devices/xiaomi-cannong/` en este repositorio.

## El telefono

| | |
|---|---|
| Modelo | Xiaomi Redmi Note 9T (`M2007J22G`) |
| Codename | `cannong` (el Redmi Note 9 5G es `cannon`) |
| SoC | MediaTek MT6853T (familia Dimensity 700/720); DT stock: `mediatek,MT6853` |
| CPU / GPU | 2x Cortex-A76 + 6x Cortex-A55 / Mali-G57 MC2 (Panfrost en mainline) |
| RAM / almacenamiento | 4 GB / 64-128 GB UFS (UFSHCI `11270000.ufshci`) |
| Pantalla | 6,53" 1080 x 2340, 60 Hz; `LCM_name=dsi_vdo_j22_43_03_0c_lcm_drv` (panel "J22") |
| Tactil | FocalTech `fts` en SPI4 (`11018000.spi4`), `/dev/input/event2`; teclas `mtk-kpd` (`event1`) |
| PMIC / carga | MT6359 + sub-PMIC MT6360 (`mt6360_pmu_chg`), galga MT6359 |
| Wi-Fi / BT | MediaTek MT6631 (Wi-Fi, `soc2_0`) + connac1x (BT) |
| Camaras / sensores | 5 camaras en el HAL; bmi220 (accel/giro), akm09918 (magnetometro), luz/proximidad MTK |
| Android de fabrica | MIUI 14 Global `V14.0.4.0.SJEMIXM`, Android 12, kernel 4.14.186 |
| Cargador de arranque | LK desbloqueado (`unlocked: yes`, verified boot orange), Magisk 31.1 en `boot` |

Los volcados y blobs del vendedor viven **fuera del repo**, en
`D:\Documentos\CheipOS\Xiaomi Redmi Note 9T\cannong-dump\`. Resumen con
evidencia en [docs/HARDWARE-cannong.md](docs/HARDWARE-cannong.md).

## Estado (2027-01-02)

| Fase | Estado |
|---|---|
| Linea base Android: ROM oficial, Magisk/root, ADB, captura de logs, volcado stock | **hecho y probado** el 2026-12-30 |
| Build mainline | kernel `7.3.0` (`mt6853-mainline/linux` commit `43bc14ae`), config, DTS, initramfs e imagenes `boot` compilados en host |
| Pruebas en la particion `boot` | 32 imagenes construidas y probadas en el telefono (v1 a v32); tras cada intento fallido restaure el respaldo de la `boot` stock |
| v7 (ultimo intento parado en LK) | AVB, overlay del dtbo, chequeos de `/scp` y memoria pasan, `mblock_sanity_check:PASS`; LK se queda en bucle en `reserved_memory_conflict_check` |
| Arranque mainline (v8) | **arranca el kernel mainline** `7.3.0-g8011896ca913-dirty` hasta la shell `pecm30 # ` del initramfs; consola por el gadget serie USB (CDC ACM, COM13), `ramoops`/pstore registrado por bootargs |
| Pantalla (v18) | Los drivers del panel J22 y del backlight LM36273 enlazan: `J22 prepare`, `J22 init sequence done, err=0`, DCS power mode `0x9c`; `mediatek-drm` crea `fb0` (`mediatekdrmfb`, 1080x2340, stride 4352) y `card1-DSI-1` queda `connected`/`enabled`. v14 igualo la temporizacion VDO no-DSC de MT6853 al GPL; v15 y v16 leyeron los registros del LM36273 por I2C y probaron `0x0c=0x26`; v17 (kernel `#8`) uso el modo relay del DSC0 y siguio gris con `commit wait timed out`. v18 (flasheado, kernel `#9`) salta DSC0 y enlaza DITHER0 directamente con DSI0 (bypass de SPR0): MMSYS `f10=1 f20=1 f2c=0 f30=1`, `DSC_CON=0x10` (solo BYPASS), `DSI_INTSTA=0x80000790` sin `BUFFER_UNDERRUN` ni `INP_UNFINISH`, `FRAME_DONE` se vuelve a activar tras borrarlo y no hay `commit wait timed out`. Con `fb0` en blanco y brillo 2047, el capitan ve **la terminal/consola con fondo blanco** en la pantalla fisica |
| Tactil (v29/v30) | El driver FocalTech FT8720M por SPI (parche `0007`) enlaza y crea `fts_ts` en `/dev/input/event3`. El chip no tiene flash y arranca en modo ROM: el driver sube `focaltech_ft8720m.fw` (180.224 B, copia de `focaltech_ts_fw_xinli3th.bin`, fuera del repo) a PRAM/DRAM en cada arranque. v29: `fw loaded: 180224 bytes`, pram 63996, dram 4904, `ecc ok at 000000 len 63996: e656`, `ecc ok at 000000 len 4904: e785`, `firmware started, chip id 87`, `fw task done`; al tocar el teclado en pantalla el tactil responde en la pantalla fisica. v30 mantiene el mismo comportamiento y el tactil queda confirmado tambien en la pantalla fisica: solo los diagnosticos pasan a `dev_dbg`, el probe ya no lee el chip ni el firmware y se corrige el texto de Kconfig. Capturas en `capturas/v29-serial/`, `capturas/v29-touch/` y `capturas/v30-serial/` |
| Cheip OS (H4) | **arranca hasta la pantalla de bienvenida; en v32 el tactil funciona dentro de Cheip OS** (2027-01-02, aun sin foto): `cheip-shell-0.6.46-r0`, `postmarketos-ui-cheip-0.6.46-r0` y `cheip-device-xiaomi-cannong-0.1.0-r0` instalados en `userdata` interno; arranca hasta `graphical.target` con `cheip-shell.service` activo y SSH en `user@172.16.42.1`. v32 (`boot-cheip-v32.img`, kernel v30): `FocalTech FT8720M touchscreen ready`, `firmware started, chip id 87` a los 16,1 s, `fts_ts` en `/dev/input/event3`, IRQ 28 `fts_ts`; el capitan confirma que el tactil responde en Cheip OS en la pantalla fisica. El resto de drivers no funcionan todavia en Cheip OS. Capturas en `capturas/h4-rootfs/`, `capturas/h4-serial/`, `capturas/v31-cheip-serial/` y `capturas/v32-cheip-serial/` |
| GPU, Wi-Fi, Bluetooth, audio, sensores, carga, modem, datos USB... | pendiente |
El registro con una fila por intento es [experimentos.md](experimentos.md). En corto:

- v1 y v2: primeras imagenes, con FDT crudo en el campo `dtb` y sin footer AVB; ADB no volvio y el pstore capturado era solo del Android stock.
- v3: tabla DT; LK lee la tabla pero AVB rechaza la imagen (sin footer AVB, `avb_ret = 6`).
- v4: footer AVB y vbmeta de la stock; AVB pasa, pero LK no puede crear `/firmware` porque al FDT le falta hueco libre.
- v5: hueco y reubicacion de strings; el overlay del dtbo falla porque el DTB no tiene `/__symbols__`.
- v6: 62 stubs y `__symbols__` generados; el overlay pasa y LK corta en `mt_boot.c:1120` porque no hay nodo `mediatek,scp`.
- v7: stub `scp` deshabilitado y nodo `zone-movable-cma-memory`; esos chequeos pasan, `mblock_sanity_check:PASS`, y LK se queda en bucle en `reserved_memory_conflict_check:1707 failed i:6 0:1:1:1`.
- v8: fuera de la DTS todos los nodos de `/reserved-memory` que inyecta LK (los anade el mismo como `mblock-<n>-<name>` tras su chequeo) y `ramoops.*` por bootargs. El telefono enumera un gadget USB CDC ACM + ECM, la shell del initramfs responde en COM13 y el log del kernel muestra los 32 nodos `mblock-*` de LK, `ramoops`/pstore registrado y UFS funcionando. Wi-Fi sigue sin firmware (`mediatek/mt6853/soc2_0_ram_mcu_3c_1_hdr.bin`).
- v9: un solo cambio en `drivers/gpu/drm/sysfb/simpledrm.c`: si el framebuffer cae en `System RAM` (LK lo reserva `map non-reusable`, sin `no-map`, asi que esta en el mapeo lineal), usa `devm_memremap(..., MEMREMAP_WB)` + `iosys_map_set_vaddr` en vez de `devm_ioremap_wc`, que arm64 rechaza sobre RAM. `simpledrm` enlaza, `fb0`/`fbcon` (1080x2340, 135x146) y `/dev/dri/card0` existen; la pantalla fisica esta pendiente de confirmar porque a los 31,7 s el kernel apaga `panel-bias-positive`/`panel-bias-negative` (reguladores sin consumidor al no haber driver del panel J22).
- v10: un solo cambio en la DTS: `regulator-always-on` en `panel_pos` (GPIO137, VSP) y `panel_neg` (GPIO138, VSN). Los dos reguladores de polarizacion siguen en `state=enabled` pasados los 31,7 s (donde v9 los apagaba) y al menos hasta los 4 min de uptime; `simpledrm`, `fb0` y `fbcon` funcionan igual que en v9 sin errores. La pantalla fisica sigue totalmente negra y `/sys/class/backlight` esta vacio: el corte de polarizacion no era la unica causa, porque mainline no tiene driver del panel J22 (`j22_43_03_0c,vdo`; `mediatek-drm` solo anuncia componentes y nunca enlaza `dsi@14013000`) ni driver del backlight FT8720M.
- v11: primer port de los drivers del panel J22 y del LM36273. `lm36273-backlight 7-0011` enlaza (`LM36273 bias up, backlight at 2047/2047`), `mediatek-drm` enlaza el DSI y crea `fb0: mediatekdrmfb` 1080x2340; `card1-DSI-1` queda `connected`/`enabled`. Esa revision del driver no tenia trazas propias; el resultado fisico no consta.
- v12: el driver J22 imprime `J22 prepare`, `J22 init sequence done, err=0` y DCS power mode `0x9c`; `DSI_TXRX_CTRL=0x0001007C` (DIS_EOT activado). `fb0`/DRM activos (`plane[37]` con fb de fbcon 1080x2340 pitch 4352, CRTC `active=1`), pero el IRQ del DSI sigue en 9 durante 2 s; los rellenos de fb y el brillo se aceptan. Resultado fisico no consta.
- v13: unico cambio en el kernel frente a v12: `DSI_TXRX_CTRL=0x0001003C` (DIS_EOT borrado, EOT activado como el `MIPI_DSI_MODE_EOT_PACKET` del GPL). Mismo arranque, panel responde, `fb0` y DRM activos; el blanco en `/dev/fb0` y el brillo 2047 se aceptan, DRM `enabled connected`. El capitan ve gris uniforme, sin imagen y sin cambio de brillo.
- v14: flasheado con fastboot (`product: cannong`); kernel `#7 SMP PREEMPT Thu Dec 31 17:30:25 CET 2026`. Parche nuevo `0005-drm-mediatek-mtk-dsi-mt6853-use-vendor-vdo-timing.patch`: para MT6853 sin DSC, los bytes horizontales se alinean a 4 sin restar los ciclos D-PHY y no se reescribe `DSI_HSTX_CKL_WC`, como el driver GPL de MT6853. La captura confirma `HSA_WC=0x2C`, `HBP_WC=0x38`, `HFP_WC=0x14C`, `HSTX_CKL_WC=0x00010000`; el relleno blanco de `fb0` y el brillo 0/2047 se aceptan, DRM `enabled connected`, bias `enabled`. El capitan sigue viendo **gris uniforme, sin imagen**. Captura en `capturas/v14-serial/`, detalle en `experimentos.md`.
- v15: v14 (kernel `#7`) flasheada otra vez con herramientas I2C en el initramfs. Con `fb0` en blanco, el capitan ve gris uniforme con brillo 2047, 0 y 2047 otra vez. `i2cget` lee el LM36273 en i2c7@0x11: `REV=0x05`, `BC1=0x60`, `BC2=0xcd`, `BL_ENABLE=0x17`, `BIAS_CONF1=0x9e`, `BIAS_CONF2=0x11`, `VPOS/VNEG=0x1e`, `OPTION1=0x26`, `OPTION2=0x75`; con brillo 2047 da `BB_LSB/MSB=0x01/0xf3`, con brillo 0 da `0x00/0x00` y `BC2=0xcd`. En esa captura `fb0_blank=4`. Captura en `capturas/v15-lm36273/`, detalle en `experimentos.md`.
- v16: prueba de `0x0c=0x26` (`i2cset -f -y 7 0x11 0x0c 0x26 b`) sobre v14 con brillo 2047 y 0, `fb0` en blanco y `blank=0`. El registro se lee de vuelta como `0x26` y la pantalla sigue gris uniforme en 2047, 0 y 2047 otra vez. Los logs de Android leidos en la misma sesion dan los mismos valores del LM36273 salvo `0x0c=0x26` y `BB_LSB/MSB=0x07/0xf0` en 2047. Captura en `capturas/v16-mainline-0c26/`, comparacion con Android en `experimentos.md`.
- v17: parche nuevo `0006-drm-mediatek-mtk-dsc-use-relay-mode-when-mt6853-panel-has-no-dsc.patch`: para `mt6853_dsc` sin `dsc` (panel J22), `mtk_dsc_config()` escribe solo `DSC_RELAY` (bit 5) y `mtk_dsc_start()` no escribe `DSC_EN`; la rama de PECM30 con DSC no cambia. Flasheado con fastboot (kernel `#8`): `DSC_CON=0x00000030`, `DSC_SHADOW=0x40`, `DSI_INTSTA=0x80005790` (busy, `BUFFER_UNDERRUN`, `INP_UNFINISH`), y `dmesg` muestra ahora `commit wait timed out` en DSI-1 y `sync_state() pending due to 14012000.dsc`. El relleno blanco de `fb0` y el brillo 2047 se aceptan, pero el capitan sigue viendo **gris uniforme, sin imagen**. Captura en `capturas/v17-dsc-relay/`, detalle en `experimentos.md`.
- v18: parche nuevo `0006-drm-mediatek-mt6853-route-non-dsc-panels-directly-dither-to-dsi.patch`, que sustituye al parche relay de v17 (se revierte el cambio en `mtk_ddp_comp.c`). Para un panel sin DSC en MT6853, `mtk_crtc_bypass_dsc()` en `mtk_crtc.c` salta DSC0 en `hw_init`/`hw_fini` y enlaza DITHER0 directamente con DSI0, con rutas directas en `mt6853-mmsys.h` (DITHER0 -> bypass de SPR0 -> DSI0: `0xf20=BIT(0)`, `0xf2c=0`, `0xf10=BIT(0)`, `0xf30=1`); PECM30 con DSC y MT8195 no cambian. Flasheado con fastboot (kernel `#9`): `DSC_CON=0x10`, `DSI_INTSTA=0x80000790`, `FRAME_DONE` se vuelve a activar tras borrarlo, no hay `commit wait timed out`, y con `fb0` en blanco y brillo 2047 el capitan ve **la terminal/consola con fondo blanco** en la pantalla fisica. Captura en `capturas/v18-serial/`, detalle en `experimentos.md`.
- v19: parche nuevo `0007-input-focaltech-add-ft8720m-spi-driver.patch` (driver FocalTech FT8720M/FT8719 por SPI, lee `focaltech_ft8720m.fw`, pram 63996 B y dram 4904 B); `build.sh` aplica `0001` a `0007` y el DTS anade timings del CS, `vdd-supply = <&mt6360_ldo2>` y LDO2 `VTP` 2.8 V always-on. Flasheado con fastboot (kernel `#10`): el driver enlaza y crea `fts_ts` en `/dev/input/event3`, el ROM bootloader contesta (`0x87 0x20`), pero sin firmware el chip id es `0xef` y no hay eventos. Captura en `capturas/v19-tactil/`, detalle en `experimentos.md`.
- v20: mismo kernel `#10` e `Image-v19.gz`; initramfs v20 con `lib/firmware/focaltech_ft8720m.fw` (180.224 B, copia de `focaltech_ts_fw_xinli3th.bin`, fuera del repo). Flasheado con fastboot: el firmware se carga (`fw loaded: 180224 bytes`, pram 63996, dram 4904, ECC OK, `firmware started, chip id 87`, `fw task done`) y al tocar y deslizar llegan eventos por `/dev/input/event3`. Captura en `capturas/v20-tactil/`, detalle en `reportes/2027-01-02-tactil.md`.
- v21: revision del driver tactil con trazas de estado SPI: la escritura a `0x55` devuelve estado `03` y todas las lecturas `0b`, boot id `00 00`, asi que el probe falla (`-ENODEV: FocalTech FT8720M not found`) y `spi4.0` se queda sin driver. Captura en `capturas/v21-serial/`.
- v22: mas trazas de transferencia (velocidad, tx, rx); mismas lecturas en blanco y mismo `-ENODEV`. Captura en `capturas/v22-serial/`.
- v23: el driver identifica el chip por el ROM bootloader (`boot id 87 20`), pero los registros de aplicacion siguen en `0xef` y el probe espera hasta `-ETIMEDOUT: touch firmware did not start` (probe -110). Captura en `capturas/v23-serial/`.
- v24: el probe ya no exige que el firmware arranque: el driver enlaza, crea `fts_ts` en `/dev/input/event3` con `firmware 0xef`, sin eventos. Captura en `capturas/v24-serial/`.
- v25: el driver incorpora la subida de firmware al RAM por el ROM bootloader (PRAM/DRAM con ECC) leyendo `focaltech_ft8720m.fw`, y la config lleva `CONFIG_EXTRA_FIRMWARE="focaltech_ft8720m.fw"` con un archivo de muestra; la captura solo muestra la shell de depuracion de postmarketOS con pstore vacio. Captura en `capturas/v25-pstore/`.
- v26 / v26b: la tarea de firmware a los 15 s no encuentra el archivo (`Direct firmware load for focaltech_ft8720m.fw failed with error -2`). Captura en `capturas/v26b-serial/`.
- v27: muestra de firmware (131.072 B) anadida al initramfs: se sube (`fw loaded: 131072 bytes`, pram 123464, dram 16022) pero el ECC no cuadra (`host ffa9 tp 16ea`) y la subida falla con -5. Captura en `capturas/v27-serial/`.
- v28: sondas de ECC en bloques mas pequenos de la muestra dan `DIFF` en casi todos; la subida falla con -5. Captura en `capturas/v28-serial/`.
- v29: firmware real `focaltech_ft8720m.fw` (180.224 B, copia de `focaltech_ts_fw_xinli3th.bin`, fuera del repo): `fw loaded: 180224 bytes`, pram 63996, dram 4904, ECC OK (`e656`, `e785`), `firmware started, chip id 87`, `fw task done`; al tocar el teclado en pantalla el tactil responde en la pantalla fisica. Capturas en `capturas/v29-serial/` y `capturas/v29-touch/`.
- v30: mismo comportamiento que v29 (tactil confirmado en la pantalla fisica); solo los diagnosticos del driver pasan a `dev_dbg`, el probe ya no lee el chip ni el firmware y se corrige el texto de Kconfig. Flasheado con fastboot (kernel `#11`): `FocalTech FT8720M touchscreen ready`, `firmware started, chip id 87` a los 16,1 s, `fts_ts` en `/dev/input/event3` e IRQ 28 `fts_ts`. Captura en `capturas/v30-serial/`.
- v31: arranque de Cheip OS con el kernel v30 (`boot-cheip-v31.img`, sha256 `2b566b713d2b1893a8a732dde372b685f08e3f000035800dbfb27c8b2034856e`): systemd llega a `graphical.target` con `cheip-shell.service` activo, pero el driver tactil pide `focaltech_ft8720m.fw` a los 15,8 s, antes de que se monte el rootfs. El initramfs de pmOS fija `firmware_class.path=/lib/firmware/postmarketos` al arrancar y la espera de `pmos.debug-shell` retrasa el montaje del rootfs, asi que la peticion falla con `-2`. Captura en `capturas/v31-cheip-serial/`.
- v32: mismo kernel y DTB que v31; el unico cambio es el initramfs con `focaltech_ft8720m.fw` en `/lib/firmware/postmarketos/` (el rootfs tambien lo tiene en `/usr/lib/firmware/postmarketos/`). `boot-cheip-v32.img` sha256 `7d282fa999db47f02a299c842edd74fe7839e7684f88a8d3022f1e42288c3b2d`. Dentro de Cheip OS: `FocalTech FT8720M touchscreen ready`, `firmware started, chip id 87` a los 16,1 s, `fts_ts` en `/dev/input/event3`, IRQ 28 `fts_ts` (contador de 3 a 18 tras tocar); el capitan confirma que el tactil funciona en Cheip OS en la pantalla fisica. Captura en `capturas/v32-cheip-serial/`.

Aqui no se reparte ninguna imagen `boot`. Las capturas, imagenes y respaldos son
locales y git los ignora.

## Por donde seguir

- [docs/INVESTIGACION.md](docs/INVESTIGACION.md): fuentes recopiladas y que aporta cada una.
- [docs/PLAN.md](docs/PLAN.md): fases del port y criterio medible de cada intento.
- [docs/BUCLE.md](docs/BUCLE.md): el bucle Android+Magisk -> build -> fastboot -> logs.
- [docs/HARDWARE-cannong.md](docs/HARDWARE-cannong.md): ficha de hardware con evidencia.
- [docs/DRIVERS-cannong.md](docs/DRIVERS-cannong.md): matriz de drivers (stock 4.14 frente a mt6853-mainline).
- [experimentos.md](experimentos.md): intentos v1 a v32, causa raiz y evidencia de cada uno.
- [devices/xiaomi-cannong/](devices/xiaomi-cannong/): carpeta destinada al PR de cheip-os.
- [reportes/](reportes/): acta de cada sesion de trabajo (empezar por [2026-12-30-kernel.md](reportes/2026-12-30-kernel.md)).
- [docs/PROMPT-DOCUMENTACION.md](docs/PROMPT-DOCUMENTACION.md): plantilla de documentacion de cannong (incluye las normas de lo que no debe salir en este repo publico).

## Kernel

Kernel mainline de https://github.com/mt6853-mainline/linux, fijado al commit
`43bc14ae190f2fc181113e4f1fd594b937bb24f9` (rama `pecm30-v7.3`). El tarball de
ese commit tiene sha512
`52fd3688577634c16d9f58a698852a0e91f737ee7649519f4a15e3fd642a93cd1377ba5d17aa1a34889ee775a6655c89e56684949e213dafbaa2127670bb90ce`.
`devices/xiaomi-cannong/build.sh` lo verifica antes de compilar; los detalles
estan en [devices/xiaomi-cannong/kernel/README.md](devices/xiaomi-cannong/kernel/README.md).

## Herramientas

- Lectura (probadas en el telefono): `bash tools/estado.sh`, `bash tools/leer-pstore.sh`, `bash tools/capturar-logs.sh`.
- `bash tools/construir-boot.sh <salida.img>`: genera la imagen `boot` en host (tabla DT, stubs del dtbo, footer AVB de una `boot.img` stock). Usado para v1 a v32.
- `tools/captura-v14-serial.sh` y `tools/captura-lm36273-i2c.sh`: scripts de shell pegados por COM13 para las capturas de v14 a v17 (relleno blanco de fb0, brillo y registros DSI y del LM36273).
- `bash tools/probar-boot.sh <imagen.img> --si`: borrador, sin ejecutar (escribe en `boot`: solo el capitan y con visto bueno).
- `bash devices/xiaomi-cannong/build.sh`: reproduce el kernel fijado, el initramfs y `boot-mainline.img` en host.

## Mapa del repo

| Ruta | Contenido |
|---|---|
| `README*.md` | Este archivo en ingles, espanol, chino, ruso y arabe |
| `devices/xiaomi-cannong/` | Carpeta destinada al PR de cheip-os |
| `devices/xiaomi-cannong/kernel/` | DTS, config, parches `0001-...` a `0007-...` y notas del kernel |
| `devices/xiaomi-cannong/build.sh` | Build reproducible en host |
| `docs/` | Investigacion, plan, bucle, hardware y drivers |
| `reportes/` | Actas de cada sesion |
| `tools/` | Scripts de lectura y el empaquetador de `boot` |

## Licencia

GPL-3.0-or-later, la misma que Cheip OS. Ver [LICENSE](LICENSE).
