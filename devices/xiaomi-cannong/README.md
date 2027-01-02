# devices/xiaomi-cannong

Carpeta destinada al pull request de Cheip OS para el Xiaomi Redmi Note 9T
(`cannong`, MediaTek MT6853T). **El kernel mainline ya arranca en el telefono
hasta la shell del initramfs; los drivers mainline del panel J22 y del
backlight LM36273 enlazan y la pantalla fisica muestra la terminal/consola con
fondo blanco (boot v18, 2027-01-01); desde v29 (2027-01-02) el tactil
FocalTech FT8720M sube su firmware real a la RAM del chip y el tactil responde
en la pantalla fisica sobre el teclado en pantalla; v30 mantiene lo mismo
(tactil confirmado en la pantalla fisica) con los diagnosticos en `dev_dbg`;
v32 usa ese mismo kernel en Cheip OS y el tactil funciona dentro de la
interfaz (confirmado en la pantalla fisica)**. El rootfs de Cheip OS (H4)
tambien arranca en el telefono desde `userdata` interno: `graphical.target`,
`cheip-shell.service` activo y SSH en `user@172.16.42.1` (`cheip-shell`
0.6.46, `postmarketos-ui-cheip` 0.6.46, `cheip-device-xiaomi-cannong`
0.1.0). `works` incluye `display`, `touch`, `backlight`, `boot` y `shell`; el
resto sigue en `missing`. Lo que no se ha probado en el telefono esta en
`missing`; las pruebas en el telefono son las 32 imagenes `boot` (v1 a v32)
y la instalacion del rootfs H4; ver `experimentos.md` y
`reportes/2027-01-02-tactil.md`.

## Que hay aqui

| Pieza | Estado | Nota |
|---|---|---|
| `device.json` | borrador | esquema valido para `tools/device_check.py`; `works`/`missing` se llenan solo con lo probado |
| `kernel/` | DTS, config y parches en host | parches `0001` a `0007` sobre `mt6853-mainline/linux` (commit fijado): `0001-arm64-dts-mediatek-add-xiaomi-cannong.patch` (859 lineas, regenerado en v10), `0002-drm-simpledrm-map-System-RAM-framebuffer-via-memremap.patch` (49 lineas, v9), `0003` y `0004` (panel J22 y LM36273, v11-v13), `0005-drm-mediatek-mtk-dsi-mt6853-use-vendor-vdo-timing.patch` (v14) y `0006-drm-mediatek-mt6853-route-non-dsc-panels-directly-dither-to-dsi.patch` (v18, ruta directa DITHER0->DSI0) y `0007-input-focaltech-add-ft8720m-spi-driver.patch` (driver FocalTech FT8720M por SPI, subida de firmware a RAM y multi-touch B, v19-v30) |
| `kernel/mt6853-cannong.dts` | v30 | DTS con timings del CS, `vdd-supply = <&mt6360_ldo2>`, LDO2 `VTP` 2.8 V always-on y tactil FT8720M en SPI4; DTB 42.749 B sha256 `bd635ccd7978dbb6be81a4f5cf745aa805891473cd7a8988a49a0d9ed0df47fb` sin cambios desde v19; `dtc` rc=0 sin warnings; `regulator-always-on` en `panel_pos` y `panel_neg`; panel J22 y LM36273 enlazados en v11-v30 |
| `kernel/config-xiaomi-cannong.aarch64` | hecho | `.config` final; base en `defconfig-xiaomi-cannong.base` (PECM30 + cambios de cannong) |
| `kernel/defconfig-xiaomi-cannong.base` | hecho | fragmento de defconfig |
| `pmaports/linux-xiaomi-cannong/APKBUILD` | pendiente | mismo patron que `realme-rmp2103-port` (sha512 del tarball verificado) |
| `build.sh` | hecho en host | compila kernel, initramfs y `boot-mainline.img` con el tarball fijado y su sha512 |
| `install.json` | pendiente | cuando haya pasos ejecutados de verdad |
| fotos | pendiente | solo fotos reales del telefono con Cheip OS |

## Pruebas hechas en el telefono

Solo en la particion `boot`, restaurando la stock despues de cada intento. Las
30 imagenes y lo observado en cada una estan en `experimentos.md`:
v1-v7 se quedaron en LK; v8 pasa LK (sin nodos que pisen su lista de memoria)
y arranca el kernel mainline `7.3.0-g8011896ca913-dirty` hasta la shell del
initramfs, con consola serie en el gadget USB (CDC ACM) y `ramoops`/pstore
registrado por bootargs. v9 arranca igual y ademas `simpledrm` enlaza el
framebuffer de LK (`0x7be80000/0x1d80000`, mapeado con `memremap`) y crea
`fb0`/`fbcon`. v10 anade `regulator-always-on` a `panel_pos`/`panel_neg` y la
polarizacion aguanta. v11-v13 portan los drivers del panel J22 y del LM36273:
enlazan, el panel responde DCS (`0x9c`) y `mediatek-drm` crea `fb0`
(`mediatekdrmfb`, 1080x2340) y `card1-DSI-1`; la pantalla sigue gris. v14
iguala la temporizacion VDO no-DSC de MT6853 al GPL; v15 y v16 leen los
registros del LM36273 por I2C (coinciden con Android salvo `0x0c` y
`BB_LSB/MSB` a 2047) y prueban `0x0c=0x26`; la pantalla sigue gris. v17 pone
DSC0 en modo relay y la pantalla sigue gris, con `commit wait timed out`. v18
sustituye el relay por la ruta directa DITHER0->DSI0 (bypass de SPR0) para
paneles sin DSC en MT6853: `DSC_CON=0x10` (solo BYPASS), `DSI_INTSTA=0x80000790`
sin `BUFFER_UNDERRUN` ni `INP_UNFINISH`, `FRAME_DONE` se reafirma tras
borrarlo, sin `commit wait timed out`; al llenar `fb0` de blanco el capitan ve
**la terminal/consola con fondo blanco** en la pantalla fisica. v19 mete el
driver FocalTech FT8720M (parche `0007`): enlaza y crea `fts_ts` en
`/dev/input/event3`, el ROM bootloader contesta (`0x87 0x20`), pero sin
firmware el chip id es `0xef` y no hay eventos. v20 lleva el firmware
`focaltech_ft8720m.fw` (180.224 B, fuera del repo) en el initramfs: se carga
(`fw loaded: 180224 bytes`, pram 63996, dram 4904, ECC OK, `firmware started,
chip id 87`), y al tocar y deslizar llegan eventos por `/dev/input/event3`
(`EV_ABS` 0x2f/0x35/0x36/0x39/0x30 y `EV_KEY` 0x14a BTN_TOUCH). v21-v24
prueban revisiones del driver: el SPI devuelve estado `03` y lecturas `0b`
(`-ENODEV`), luego el ROM bootloader identifica el chip (`87 20`) pero la
aplicacion sigue en `0xef` (`-ETIMEDOUT`, probe -110), y v24 enlaza con
`firmware 0xef` sin eventos. v25-v28 desarrollan la subida de firmware a RAM
(PRAM/DRAM con ECC): v26/v26b no encuentra `focaltech_ft8720m.fw` (`-2`); v27
sube una muestra de 131.072 B pero el ECC falla (`host ffa9 tp 16ea`, -5); v28
sonda bloques menores con `DIFF`. v29 sube el firmware real de 180.224 B
(`fw loaded: 180224 bytes`, pram 63996, dram 4904, `ecc ok ... e656`,
`ecc ok ... e785`, `firmware started, chip id 87`, `fw task done`) y al tocar
el teclado en pantalla el tactil responde en la pantalla fisica. v30 limpia
el driver sin cambiar el comportamiento (tactil confirmado en la pantalla
fisica) (diagnosticos en `dev_dbg`, probe sin
lecturas del chip ni del firmware, Kconfig corregido) y en el telefono muestra
`FocalTech FT8720M touchscreen ready` y `firmware started, chip id 87`. v31
arranca Cheip OS con ese kernel (`boot-cheip-v31.img`) pero el driver pide el
firmware a los 15,8 s, antes de montar el rootfs (el initramfs de pmOS fija
`firmware_class.path=/lib/firmware/postmarketos` y `pmos.debug-shell`
retrasa el montaje), y falla con -2; v32 anade `focaltech_ft8720m.fw` al
initramfs en `/lib/firmware/postmarketos/` y dentro de Cheip OS el firmware
carga (`firmware started, chip id 87` a los 16,1 s), `fts_ts` queda en
`/dev/input/event3` con IRQ 28 y el capitan confirma que el tactil responde
dentro de Cheip OS en la pantalla fisica.

El rootfs de Cheip OS (H4) se instalo en `userdata` interno y arranca hasta
`graphical.target` con `cheip-shell.service` activo (SSH `user@172.16.42.1`,
pw `cannongcheip`). En v32 el tactil funciona dentro de Cheip OS (confirmado
en la pantalla fisica). GPU, Wi-Fi, Bluetooth, audio, sensores, carga, modem
y datos USB siguen pendientes.

## Reglas (de docs/PORTING.md y de la experiencia del realme)

- `devices/<codename>` no lleva blobs del vendedor, ni imagenes, ni ROMs.
- Lo que no se ha visto funcionar en **este** telefono va en `missing`.
- El kernel se fija a un commit exacto con sha512 del tarball en el APKBUILD y
  anotado en `kernel/README.md`.
- La PR a cheipstudio-cmyk/cheip-os toca solo `devices/xiaomi-cannong/` (y
  `site/devices.json` si toca).
