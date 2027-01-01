# devices/xiaomi-cannong

Carpeta destinada al pull request de Cheip OS para el Xiaomi Redmi Note 9T
(`cannong`, MediaTek MT6853T). **El kernel mainline ya arranca en el telefono
hasta la shell del initramfs; los drivers mainline del panel J22 y del
backlight LM36273 enlazan y la pantalla fisica muestra la terminal/consola con
fondo blanco (boot v18, 2027-01-01)**, pero
todavia no hay ningun servicio de Cheip OS funcionando: `works` solo incluye
`display` y el resto sigue en `missing`. Lo que no se ha probado en el telefono
esta en `missing`; las pruebas en el telefono son las 18 imagenes `boot`
(v1 a v18); ver `experimentos.md`.

## Que hay aqui

| Pieza | Estado | Nota |
|---|---|---|
| `device.json` | borrador | esquema valido para `tools/device_check.py`; `works`/`missing` se llenan solo con lo probado |
| `kernel/` | DTS, config y parches en host | parches `0001` a `0006` sobre `mt6853-mainline/linux` (commit fijado): `0001-arm64-dts-mediatek-add-xiaomi-cannong.patch` (859 lineas, regenerado en v10), `0002-drm-simpledrm-map-System-RAM-framebuffer-via-memremap.patch` (49 lineas, v9), `0003` y `0004` (panel J22 y LM36273, v11-v13), `0005-drm-mediatek-mtk-dsi-mt6853-use-vendor-vdo-timing.patch` (v14) y `0006-drm-mediatek-mt6853-route-non-dsc-panels-directly-dither-to-dsi.patch` (v18, ruta directa DITHER0->DSI0) |
| `kernel/mt6853-cannong.dts` | v18 | DTS sin cambios desde v11; DTB 42.578 B sha256 `924e6f5a70d91b373375b0d39e73f7ccfaa22684ed95b02aa960cf5c221cd53c`; `dtc` rc=0 sin warnings; `regulator-always-on` en `panel_pos` y `panel_neg`; panel J22 y LM36273 enlazados en v11-v18 |
| `kernel/config-xiaomi-cannong.aarch64` | hecho | `.config` final; base en `defconfig-xiaomi-cannong.base` (PECM30 + cambios de cannong) |
| `kernel/defconfig-xiaomi-cannong.base` | hecho | fragmento de defconfig |
| `pmaports/linux-xiaomi-cannong/APKBUILD` | pendiente | mismo patron que `realme-rmp2103-port` (sha512 del tarball verificado) |
| `build.sh` | hecho en host | compila kernel, initramfs y `boot-mainline.img` con el tarball fijado y su sha512 |
| `install.json` | pendiente | cuando haya pasos ejecutados de verdad |
| fotos | pendiente | solo fotos reales del telefono con Cheip OS |

## Pruebas hechas en el telefono

Solo en la particion `boot`, restaurando la stock despues de cada intento. Las
18 imagenes y lo observado en cada una estan en `experimentos.md`:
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
**la terminal/consola con fondo blanco** en la pantalla fisica. Aun no hay
rootfs, tactil, Wi-Fi, red USB ni servicios de Cheip OS funcionando.

## Reglas (de docs/PORTING.md y de la experiencia del realme)

- `devices/<codename>` no lleva blobs del vendedor, ni imagenes, ni ROMs.
- Lo que no se ha visto funcionar en **este** telefono va en `missing`.
- El kernel se fija a un commit exacto con sha512 del tarball en el APKBUILD y
  anotado en `kernel/README.md`.
- La PR a cheipstudio-cmyk/cheip-os toca solo `devices/xiaomi-cannong/` (y
  `site/devices.json` si toca).
