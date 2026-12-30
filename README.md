# Cheip OS en el Xiaomi Redmi Note 9T (cannong)

Cuaderno de trabajo **publico** del port de Cheip OS al Xiaomi Redmi Note 9T
(hermano del Redmi Note 9 5G: `cannon`; este es `cannong`), SoC MediaTek
MT6853T. La carpeta `devices/xiaomi-cannong/` es lo que se envia como pull
request a [cheipstudio-cmyk/cheip-os](https://github.com/cheipstudio-cmyk/cheip-os).

- Cheip OS: https://github.com/cheipstudio-cmyk/cheip-os
- Fork propio: https://github.com/vicentolabs/cheip-os
- Port hermano (MediaTek MT6768, misma forma de trabajar): https://github.com/vicentolabs/realme-rmp2103-port
- Mantenedor: vicentolabs

## El telefono

| | |
|---|---|
| Modelo | Xiaomi Redmi Note 9T (`M2007J22G`) |
| Codename | `cannong` (Redmi Note 9 5G: `cannon`) |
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

## Estado (2026-12-30)

| Fase | Estado |
|---|---|
| Linea base Android: ROM oficial, Magisk/root, ADB, captura de logs, volcado stock | **hecho y probado** el 2026-12-30 |
| Mainline en cannong | kernel, config, DTS, initramfs y `boot.img` compilados en host (2026-12-30); sin flashear |
| DTS de cannong sobre `mt6853.dtsi` | compilado sin errores (`mt6853-cannong.dtb`); sin probar en telefono |
| Primer arranque mainline (consola/pstore) | pendiente (lo prueba el capitan) |
| Pantalla, tactil, GPU, USB, shell Cheip... | pendiente |

## Por donde seguir

- [docs/INVESTIGACION.md](docs/INVESTIGACION.md): fuentes recopiladas y que aporta cada una.
- [docs/PLAN.md](docs/PLAN.md): fases del port y criterio medible de cada intento.
- [docs/BUCLE.md](docs/BUCLE.md): el bucle Android+Magisk -> build -> fastboot -> logs.
- [docs/HARDWARE-cannong.md](docs/HARDWARE-cannong.md): ficha de hardware con evidencia.
- [devices/xiaomi-cannong/](devices/xiaomi-cannong/): carpeta destinada al PR de cheip-os.
- [reportes/](reportes/): acta de cada sesion de trabajo (empezar por [la sesion inicial](reportes/2026-12-30-sesion-inicial.md)).
- [docs/PROMPT-DOCUMENTACION.md](docs/PROMPT-DOCUMENTACION.md): plantilla de documentacion rellenada para cannong (incluye las normas de lo que no debe salir en este repo publico).

## Herramientas

- Lectura (probadas en el telefono): `bash tools/estado.sh`, `bash tools/leer-pstore.sh`,
  `bash tools/capturar-logs.sh`.
- Borradores (sin ejecutar aun): `bash tools/construir-boot.sh <salida.img>` y
  `bash tools/probar-boot.sh <imagen.img> --si` (este ultimo escribe en `boot`:
  solo el capitan y con visto bueno).
