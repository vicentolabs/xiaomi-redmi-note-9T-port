[English](README.md) | [Español](README.es.md) | [中文](README.zh.md) | [Русский](README.ru.md) | [العربية](README.ar.md)

# Cheip OS en mi Xiaomi Redmi Note 9T (cannong)

Estoy portando Cheip OS a mi Xiaomi Redmi Note 9T (`cannong`, MediaTek MT6853T).
Este es mi cuaderno de trabajo publico: lo que pruebo, lo que responde el
telefono y lo que sigue faltando. El kernel mainline ya arranca en el telefono
hasta la shell del initramfs; `simpledrm` crea `fb0`/fbcon y la polarizacion del
panel sigue activa (boot v10, 2026-12-31), pero la pantalla fisica sigue negra
porque mainline no tiene driver del panel J22 ni de su backlight FT8720M; Wi-Fi,
red USB y Cheip OS siguen pendientes.

- Cheip OS: https://github.com/cheipstudio-cmyk/cheip-os
- Mi fork: https://github.com/vicentolabs/cheip-os
- Port hermano (realme Pad RMP2103, misma forma de trabajar): https://github.com/vicentolabs/realme-rmp2103-port
- Carpeta para la pull request: `devices/xiaomi-cannong/`
- Mantenedor: vicentolabs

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

## Estado (2026-12-31)

| Fase | Estado |
|---|---|
| Linea base Android: ROM oficial, Magisk/root, ADB, captura de logs, volcado stock | **hecho y probado** el 2026-12-30 |
| Build mainline | kernel `7.3.0` (`mt6853-mainline/linux` commit `43bc14ae`), config, DTS, initramfs e imagenes `boot` compilados en host |
| Pruebas en la particion `boot` | 10 imagenes probadas en el telefono (v1 a v10); tras cada intento fallido restaure el respaldo de la `boot` stock |
| v7 (ultimo intento parado en LK) | AVB, overlay del dtbo, chequeos de `/scp` y memoria pasan, `mblock_sanity_check:PASS`; LK se queda en bucle en `reserved_memory_conflict_check` |
| Arranque mainline (v8) | **arranca el kernel mainline** `7.3.0-g8011896ca913-dirty` hasta la shell `pecm30 # ` del initramfs; consola por el gadget serie USB (CDC ACM, COM13), `ramoops`/pstore registrado por bootargs |
| Pantalla (v10) | `simpledrm` enlaza sobre el framebuffer que reserva LK (`0x7be80000/0x1d80000`, `map non-reusable`), crea `fb0`/`fbcon` 135x146 y `/dev/dri/card0`; `regulator-always-on` mantiene `panel-bias-positive`/`panel-bias-negative` en `state=enabled` (comprobado a los 46 s y a los 4 min de uptime), pero la pantalla fisica esta totalmente negra y `/sys/class/backlight` esta vacio: mainline no tiene driver del panel `j22_43_03_0c,vdo` (`mediatek-drm` no enlaza `dsi@14013000`) ni driver de backlight |
| Rootfs, pantalla, tactil, GPU, Wi-Fi, red USB, shell Cheip... | pendiente |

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

Aqui no se reparte ninguna imagen `boot`. Las capturas, imagenes y respaldos son
locales y git los ignora.

## Por donde seguir

- [docs/INVESTIGACION.md](docs/INVESTIGACION.md): fuentes recopiladas y que aporta cada una.
- [docs/PLAN.md](docs/PLAN.md): fases del port y criterio medible de cada intento.
- [docs/BUCLE.md](docs/BUCLE.md): el bucle Android+Magisk -> build -> fastboot -> logs.
- [docs/HARDWARE-cannong.md](docs/HARDWARE-cannong.md): ficha de hardware con evidencia.
- [docs/DRIVERS-cannong.md](docs/DRIVERS-cannong.md): matriz de drivers (stock 4.14 frente a mt6853-mainline).
- [experimentos.md](experimentos.md): intentos v1 a v10, causa raiz y evidencia de cada uno.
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
- `bash tools/construir-boot.sh <salida.img>`: genera la imagen `boot` en host (tabla DT, stubs del dtbo, footer AVB de una `boot.img` stock). Usado para v1 a v10.
- `bash tools/probar-boot.sh <imagen.img> --si`: borrador, sin ejecutar (escribe en `boot`: solo el capitan y con visto bueno).
- `bash devices/xiaomi-cannong/build.sh`: reproduce el kernel fijado, el initramfs y `boot-mainline.img` en host.

## Mapa del repo

| Ruta | Contenido |
|---|---|
| `README*.md` | Este archivo en ingles, espanol, chino, ruso y arabe |
| `devices/xiaomi-cannong/` | Carpeta destinada al PR de cheip-os |
| `devices/xiaomi-cannong/kernel/` | DTS, config, parches `0001-...patch` y `0002-...patch` y notas del kernel |
| `devices/xiaomi-cannong/build.sh` | Build reproducible en host |
| `docs/` | Investigacion, plan, bucle, hardware y drivers |
| `reportes/` | Actas de cada sesion |
| `tools/` | Scripts de lectura y el empaquetador de `boot` |

## Licencia

GPL-3.0-or-later, la misma que Cheip OS. Ver [LICENSE](LICENSE).
