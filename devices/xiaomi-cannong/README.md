# devices/xiaomi-cannong

Carpeta destinada al pull request de Cheip OS para el Xiaomi Redmi Note 9T
(`cannong`, MediaTek MT6853T). **El kernel mainline ya arranca en el telefono
hasta la shell del initramfs; `simpledrm` crea `fb0`/fbcon y la polarizacion del
panel sigue activa (boot v10)**, pero
todavia no hay ningun servicio de Cheip OS funcionando: `works` esta vacio a
proposito. Lo que hay se ha compilado o simulado en host, y las pruebas en el
telefono son las 10 imagenes `boot` (v1 a v10); ver `experimentos.md`.

## Que hay aqui

| Pieza | Estado | Nota |
|---|---|---|
| `device.json` | borrador | esquema valido para `tools/device_check.py`; `works`/`missing` se llenan solo con lo probado |
| `kernel/` | DTS, config y parches en host | `0001-arm64-dts-mediatek-add-xiaomi-cannong.patch` (859 lineas, regenerado en v10) y `0002-drm-simpledrm-map-System-RAM-framebuffer-via-memremap.patch` (49 lineas, v9) sobre `mt6853-mainline/linux` (commit fijado) |
| `kernel/mt6853-cannong.dts` | v10 | DTB 42.346 B sha256 `dc81090f6d505d3da1b2514b2c365f5aaff47d6df17b4acde3b6ebd1546f9af9`; `dtc` rc=0 sin warnings; `regulator-always-on` en `panel_pos` y `panel_neg` |
| `kernel/config-xiaomi-cannong.aarch64` | hecho | `.config` final; base en `defconfig-xiaomi-cannong.base` (PECM30 + cambios de cannong) |
| `kernel/defconfig-xiaomi-cannong.base` | hecho | fragmento de defconfig |
| `pmaports/linux-xiaomi-cannong/APKBUILD` | pendiente | mismo patron que `realme-rmp2103-port` (sha512 del tarball verificado) |
| `build.sh` | hecho en host | compila kernel, initramfs y `boot-mainline.img` con el tarball fijado y su sha512 |
| `install.json` | pendiente | cuando haya pasos ejecutados de verdad |
| fotos | pendiente | solo fotos reales del telefono con Cheip OS |

## Pruebas hechas en el telefono

Solo en la particion `boot`, restaurando la stock despues de cada intento. Las
10 imagenes y lo observado en cada una estan en `experimentos.md`:
v1-v7 se quedaron en LK; v8 pasa LK (sin nodos que pisen su lista de memoria)
y arranca el kernel mainline `7.3.0-g8011896ca913-dirty` hasta la shell del
initramfs, con consola serie en el gadget USB (CDC ACM) y `ramoops`/pstore
registrado por bootargs. v9 arranca igual y ademas `simpledrm` enlaza el
framebuffer de LK (`0x7be80000/0x1d80000`, mapeado con `memremap`), crea
`fb0`/`fbcon` (1080x2340, 135x146) y `/dev/dri/card0`. v10 anade
`regulator-always-on` a `panel_pos`/`panel_neg`: la polarizacion aguanta
(`state=enabled` a los 46 s y a los 4 min de uptime, sin lineas `panel-bias` en
`dmesg`), pero la pantalla fisica sigue totalmente negra y `/sys/class/backlight`
esta vacio porque mainline no tiene driver del panel J22 (`j22_43_03_0c,vdo`;
`mediatek-drm` sigue sin enlazar `dsi@14013000`) ni del backlight FT8720M. Aun
no hay rootfs, Wi-Fi ni red USB funcionando.

## Reglas (de docs/PORTING.md y de la experiencia del realme)

- `devices/<codename>` no lleva blobs del vendedor, ni imagenes, ni ROMs.
- Lo que no se ha visto funcionar en **este** telefono va en `missing`.
- El kernel se fija a un commit exacto con sha512 del tarball en el APKBUILD y
  anotado en `kernel/README.md`.
- La PR a cheipstudio-cmyk/cheip-os toca solo `devices/xiaomi-cannong/` (y
  `site/devices.json` si toca).
