# devices/xiaomi-cannong

Carpeta destinada al pull request de Cheip OS para el Xiaomi Redmi Note 9T
(`cannong`, MediaTek MT6853T). **Es un esqueleto**: todavia no hay nada que
enviar, y `works` esta vacio a proposito porque nada en mainline se ha probado
en el telefono.

## Que habra aqui (cuando exista y este probado)

| Pieza | Estado | Nota |
|---|---|---|
| `device.json` | borrador | esquema valido para `tools/device_check.py`; `works`/`missing` se llenan solo con lo probado |
| `kernel/` | plan en `kernel/README.md` | parches numerados `0001-...patch` sobre `mt6853-mainline/linux` (commit fijado) |
| `kernel/config-xiaomi-cannong.aarch64` | pendiente | base: config de PECM30 + stock cannong |
| `pmaports/linux-xiaomi-cannong/APKBUILD` | pendiente | mismo patron que `realme-rmp2103-port` (sha512 del tarball verificado) |
| `build.sh` | pendiente | copia del patron de `realme-rmp2103-port` |
| `install.json` | pendiente | cuando haya pasos ejecutados de verdad |
| fotos | pendiente | solo fotos reales del telefono con Cheip OS |

## Reglas (de docs/PORTING.md y de la experiencia del realme)

- `devices/<codename>` no lleva blobs del vendedor, ni imagenes, ni ROMs.
- Lo que no se ha visto funcionar en **este** telefono va en `missing`.
- El kernel se fija a un commit exacto con sha512 del tarball en el APKBUILD y
  anotado en `kernel/README.md`.
- La PR a cheipstudio-cmyk/cheip-os toca solo `devices/xiaomi-cannong/` (y
  `site/devices.json` si toca).
