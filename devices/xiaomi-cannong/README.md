# devices/xiaomi-cannong

Carpeta destinada al pull request de Cheip OS para el Xiaomi Redmi Note 9T
(`cannong`, MediaTek MT6853T). **El kernel mainline ya arranca en el telefono
hasta la shell del initramfs; los drivers mainline del panel J22 y del
backlight LM36273 enlazan y la pantalla fisica muestra la terminal/consola con
fondo blanco (boot v18, 2027-01-01); en v20 (2027-01-02) el tactil FocalTech
FT8720M carga su firmware y reporta eventos por `/dev/input/event3`**. Todavia
no hay ningun servicio de Cheip OS funcionando: `works` incluye `display` y
`touch` y el resto sigue en `missing`. Lo que no se ha probado en el telefono
esta en `missing`; las pruebas en el telefono son las 20 imagenes `boot`
(v1 a v20); ver `experimentos.md` y `reportes/2027-01-02-tactil.md`.

## Que hay aqui

| Pieza | Estado | Nota |
|---|---|---|
| `device.json` | borrador | esquema valido para `tools/device_check.py`; `works`/`missing` se llenan solo con lo probado |
| `kernel/` | DTS, config y parches en host | parches `0001` a `0007` sobre `mt6853-mainline/linux` (commit fijado): `0001-arm64-dts-mediatek-add-xiaomi-cannong.patch` (859 lineas, regenerado en v10), `0002-drm-simpledrm-map-System-RAM-framebuffer-via-memremap.patch` (49 lineas, v9), `0003` y `0004` (panel J22 y LM36273, v11-v13), `0005-drm-mediatek-mtk-dsi-mt6853-use-vendor-vdo-timing.patch` (v14) y `0006-drm-mediatek-mt6853-route-non-dsc-panels-directly-dither-to-dsi.patch` (v18, ruta directa DITHER0->DSI0) y `0007-input-focaltech-add-ft8720m-spi-driver.patch` (driver FocalTech FT8720M por SPI, v19-v20) |
| `kernel/mt6853-cannong.dts` | v20 | DTS con timings del CS, `vdd-supply = <&mt6360_ldo2>`, LDO2 `VTP` 2.8 V always-on y tactil FT8720M en SPI4; DTB 42.749 B sha256 `bd635ccd7978dbb6be81a4f5cf745aa805891473cd7a8988a49a0d9ed0df47fb`; `dtc` rc=0 sin warnings; `regulator-always-on` en `panel_pos` y `panel_neg`; panel J22 y LM36273 enlazados en v11-v20 |
| `kernel/config-xiaomi-cannong.aarch64` | hecho | `.config` final; base en `defconfig-xiaomi-cannong.base` (PECM30 + cambios de cannong) |
| `kernel/defconfig-xiaomi-cannong.base` | hecho | fragmento de defconfig |
| `pmaports/linux-xiaomi-cannong/APKBUILD` | pendiente | mismo patron que `realme-rmp2103-port` (sha512 del tarball verificado) |
| `build.sh` | hecho en host | compila kernel, initramfs y `boot-mainline.img` con el tarball fijado y su sha512 |
| `install.json` | pendiente | cuando haya pasos ejecutados de verdad |
| fotos | pendiente | solo fotos reales del telefono con Cheip OS |

## Pruebas hechas en el telefono

Solo en la particion `boot`, restaurando la stock despues de cada intento. Las
20 imagenes y lo observado en cada una estan en `experimentos.md`:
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
(`EV_ABS` 0x2f/0x35/0x36/0x39/0x30 y `EV_KEY` 0x14a BTN_TOUCH). Aun no hay
rootfs, Wi-Fi, red USB ni servicios de Cheip OS funcionando.

## Reglas (de docs/PORTING.md y de la experiencia del realme)

- `devices/<codename>` no lleva blobs del vendedor, ni imagenes, ni ROMs.
- Lo que no se ha visto funcionar en **este** telefono va en `missing`.
- El kernel se fija a un commit exacto con sha512 del tarball en el APKBUILD y
  anotado en `kernel/README.md`.
- La PR a cheipstudio-cmyk/cheip-os toca solo `devices/xiaomi-cannong/` (y
  `site/devices.json` si toca).
