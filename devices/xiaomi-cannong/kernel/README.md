# Kernel de xiaomi-cannong (plan)

Estado: **plan**. No hay parches ni commit fijado todavia.

## Datos de la `boot` stock de cannong (verificados el 2026-12-30)

Leidos del header de `cannong-dump/miui/rom/.../images/boot.img` (ROM oficial
MIUI 14 `V14.0.4.0.SJEMIXM`, sha256 `2139d8bd497f1a29efe39b83869c017709386b834604e5eead4e59f247a7e11e`):

| Campo | Valor | Coincide con PECM30 |
|---|---|---|
| header_version / header_size | 2 / 1660 | si |
| pagesize | 2048 | si |
| base | `0x40000000` | si |
| kernel_addr | `0x40080000` (offset `0x00080000`) | si |
| ramdisk_addr | `0x47c80000` (offset `0x07c80000`) | si |
| tags_addr | `0x4bc80000` (offset `0x0bc80000`) | si |
| dtb_addr | `0x4bc80000` (offset `0x0bc80000`) | si |
| second_size | 0 | si |
| cmdline de la cabecera | `bootopt=64S3,32N2,64N2 buildvariant=user` | - |

El kernel stock es un gzip de 42.504.192 bytes (payload 17.477.357 bytes), DTB de
165.760 bytes. Las imagenes Magisk (`magisk_patched_boot.img`,
`magisk_rootfix_boot.img`) conservan la misma cabecera.

## Base

- Fuente: `mt6853-mainline/linux`, rama `pecm30-v7.3` (mainline con
  `arch/arm64/boot/dts/mediatek/mt6853.dtsi` y `mt6853-pecm30.dts`, Linux 7.3.x).
- Commit: **por fijar** (el primero que compile y arranque). Anotar aqui commit,
  sha512 del tarball y config; y verificarlo en `build.sh` como en
  `vicentolabs/realme-rmp2103-port`.
- Config: `config-xiaomi-cannong.aarch64` (base:
  `mt6853-mainline/pecm30-linux-rootfs/artifacts/pecm30-v7.3.config` + lo que pida
  `cannong-dump/android-stock/config-stock.txt`).

## Serie de parches prevista (se numeran cuando existan: `0001-...patch`)

1. `arm64: dts: mediatek: add xiaomi-cannong` - `mt6853-cannong.dts` sobre
   `mt6853.dtsi`: memoria/reserved-memory de cannong (ramoops `0x4d010000/0xe0000`,
   console `0x40000`, pmsg `0x10000`; ATF, TEE, SPM, SSPM, MCUPM, ADSP, MD, DRAMC,
   framebuffer de LK), `simple-framebuffer`, UART de consola, watchdog, UFS
   (`11270000.ufshci`), USB, teclas (`mtk-kpd`), PMIC MT6359 + MT6360.
2. Panel J22 (`LCM_name=dsi_vdo_j22_43_03_0c_lcm_drv`): entrada de panel y
   backlight. Confirmar primero el driver exacto (candidatos en firmware vendor:
   `FT8720M_J22_TestINI.ini`, `FT8719_J22_TestINI.ini`; revisar tambien el kernel
   GPL de Xiaomi).
3. Tactil FocalTech `fts` en SPI4 (`11018000.spi4`), nodos `ts_focal`/`touch` del DT stock.
4. Lo que pida cada subsistema segun la matriz de drivers (Wi-Fi MT6631 gen4m,
   BT connac1x, audio MT6359 + amplificadores, Panfrost Mali-G57 MC2, sensores,
   charger MT6360, modem...).

## Pistas del volcado stock (fuente: `cannong-dump/android-stock/`)

- `device-tree/chosen/bootargs`: `LCM_name=dsi_vdo_j22_43_03_0c_lcm_drv`,
  `console=tty0 console=ttyS0,921600n1`, `ramoops.mem_address=0x4d010000
  ramoops.mem_size=0xe0000 ramoops.console_size=0x40000 ramoops.pmsg_size=0x10000`,
  `androidboot.boot_devices=...11270000.ufshci`.
- `device-tree/ts_focal/compatible` = `focaltech,fts`; `device-tree/touch` = `mediatek,touch`.
- `device-tree/sound/compatible` = `mediatek,mt6853-mt6359-sound`;
  `mt6359_gauge`, `mt6359_snd`; `flashlights_mt6360`.
- `dmesg-full.txt`: `mt6360_pmu_chg`, `ufshcd bootdevice`, Wi-Fi `MT6631` (`soc2_0`).
- Kernel GPL para contrastar: `xiaomi-mt6853-devs/android_kernel_xiaomi_cannon` (lineage-20).
