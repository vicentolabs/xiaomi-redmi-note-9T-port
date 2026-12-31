# devices/xiaomi-cannong

Carpeta destinada al pull request de Cheip OS para el Xiaomi Redmi Note 9T
(`cannong`, MediaTek MT6853T). **Todavia no hay nada probado en mainline en el
telefono**: `works` esta vacio a proposito. Lo que hay se ha compilado o
simulado en host, y las unicas pruebas en el telefono son las 7 imagenes `boot`
(v1 a v7) que se quedaron en el cargador de arranque (LK); ver
`experimentos.md`.

## Que hay aqui

| Pieza | Estado | Nota |
|---|---|---|
| `device.json` | borrador | esquema valido para `tools/device_check.py`; `works`/`missing` se llenan solo con lo probado |
| `kernel/` | DTS, config y parches en host | `0001-arm64-dts-mediatek-add-xiaomi-cannong.patch` (1.056 lineas) sobre `mt6853-mainline/linux` (commit fijado) |
| `kernel/mt6853-cannong.dts` | v7 | DTB 44.837 B sha256 `09704167f109e132b7f112967d640cf6f193fd9da1da7d69f4bd6474de333253`; `dtc` rc=0 sin warnings |
| `kernel/config-xiaomi-cannong.aarch64` | hecho | `.config` final; base en `defconfig-xiaomi-cannong.base` (PECM30 + cambios de cannong) |
| `kernel/defconfig-xiaomi-cannong.base` | hecho | fragmento de defconfig |
| `pmaports/linux-xiaomi-cannong/APKBUILD` | pendiente | mismo patron que `realme-rmp2103-port` (sha512 del tarball verificado) |
| `build.sh` | hecho en host | compila kernel, initramfs y `boot-mainline.img` con el tarball fijado y su sha512 |
| `install.json` | pendiente | cuando haya pasos ejecutados de verdad |
| fotos | pendiente | solo fotos reales del telefono con Cheip OS |

## Pruebas hechas en el telefono

Solo en la particion `boot`, restaurando la stock despues de cada intento. Las
7 imagenes pasaron por LK hasta donde se indica en `experimentos.md`: v7 pasa
AVB, overlay del dtbo, `/scp`, memoria y `mblock_sanity_check:PASS`, y LK se
queda en bucle en `reserved_memory_conflict_check:1707 failed i:6 0:1:1:1`. El
kernel mainline todavia no ha arrancado.

## Reglas (de docs/PORTING.md y de la experiencia del realme)

- `devices/<codename>` no lleva blobs del vendedor, ni imagenes, ni ROMs.
- Lo que no se ha visto funcionar en **este** telefono va en `missing`.
- El kernel se fija a un commit exacto con sha512 del tarball en el APKBUILD y
  anotado en `kernel/README.md`.
- La PR a cheipstudio-cmyk/cheip-os toca solo `devices/xiaomi-cannong/` (y
  `site/devices.json` si toca).
