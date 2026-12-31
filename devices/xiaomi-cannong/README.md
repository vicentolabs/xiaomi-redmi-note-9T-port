# devices/xiaomi-cannong

Carpeta destinada al pull request de Cheip OS para el Xiaomi Redmi Note 9T
(`cannong`, MediaTek MT6853T). **El kernel mainline ya arranca en el telefono
hasta la shell del initramfs y `simpledrm` ya crea `fb0`/fbcon (boot v9)**, pero
todavia no hay ningun servicio de Cheip OS funcionando: `works` esta vacio a
proposito. Lo que hay se ha compilado o simulado en host, y las pruebas en el
telefono son las 9 imagenes `boot` (v1 a v9); ver `experimentos.md`.

## Que hay aqui

| Pieza | Estado | Nota |
|---|---|---|
| `device.json` | borrador | esquema valido para `tools/device_check.py`; `works`/`missing` se llenan solo con lo probado |
| `kernel/` | DTS, config y parches en host | `0001-arm64-dts-mediatek-add-xiaomi-cannong.patch` (857 lineas) y `0002-drm-simpledrm-map-System-RAM-framebuffer-via-memremap.patch` (49 lineas, v9) sobre `mt6853-mainline/linux` (commit fijado) |
| `kernel/mt6853-cannong.dts` | v8 | DTB 42.322 B sha256 `af49b8db0e5f11e2fe87dbe3b39c4933a6d78f6f182513aebf8c54d294fdbfc3`; `dtc` rc=0 sin warnings; sin cambios en v9 |
| `kernel/config-xiaomi-cannong.aarch64` | hecho | `.config` final; base en `defconfig-xiaomi-cannong.base` (PECM30 + cambios de cannong) |
| `kernel/defconfig-xiaomi-cannong.base` | hecho | fragmento de defconfig |
| `pmaports/linux-xiaomi-cannong/APKBUILD` | pendiente | mismo patron que `realme-rmp2103-port` (sha512 del tarball verificado) |
| `build.sh` | hecho en host | compila kernel, initramfs y `boot-mainline.img` con el tarball fijado y su sha512 |
| `install.json` | pendiente | cuando haya pasos ejecutados de verdad |
| fotos | pendiente | solo fotos reales del telefono con Cheip OS |

## Pruebas hechas en el telefono

Solo en la particion `boot`, restaurando la stock despues de cada intento. Las
9 imagenes y lo observado en cada una estan en `experimentos.md`:
v1-v7 se quedaron en LK; v8 pasa LK (sin nodos que pisen su lista de memoria)
y arranca el kernel mainline `7.3.0-g8011896ca913-dirty` hasta la shell del
initramfs, con consola serie en el gadget USB (CDC ACM) y `ramoops`/pstore
registrado por bootargs. v9 arranca igual y ademas `simpledrm` enlaza el
framebuffer de LK (`0x7be80000/0x1d80000`, mapeado con `memremap`), crea
`fb0`/`fbcon` (1080x2340, 135x146) y `/dev/dri/card0`; la pantalla fisica sigue
sin confirmar porque a los 31,7 s se apagan los reguladores `panel-bias-*` (no
hay driver del panel J22 y `mediatek-drm` no enlaza). Aun no hay rootfs, Wi-Fi
ni red USB funcionando.

## Reglas (de docs/PORTING.md y de la experiencia del realme)

- `devices/<codename>` no lleva blobs del vendedor, ni imagenes, ni ROMs.
- Lo que no se ha visto funcionar en **este** telefono va en `missing`.
- El kernel se fija a un commit exacto con sha512 del tarball en el APKBUILD y
  anotado en `kernel/README.md`.
- La PR a cheipstudio-cmyk/cheip-os toca solo `devices/xiaomi-cannong/` (y
  `site/devices.json` si toca).
