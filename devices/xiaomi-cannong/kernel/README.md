# Kernel de xiaomi-cannong

Estado: **el kernel mainline arranca en el telefono hasta la shell del initramfs, `simpledrm` crea `fb0`/`fbcon` y la polarizacion del panel aguanta (boot v10, 2026-12-31), pero la pantalla fisica sigue negra porque no hay driver del panel J22 ni del backlight FT8720M**. Antes de v8 solo se habia probado hasta LK (boot v1-v7); en v9 el framebuffer de LK se mapea con `memremap` y en v10 se confirma que el corte de polarizacion no era la unica causa.

## Base fijada

- Fuente: `mt6853-mainline/linux`, rama `pecm30-v7.3`.
- Commit: `43bc14ae190f2fc181113e4f1fd594b937bb24f9`.
- Tarball de GitHub `https://github.com/mt6853-mainline/linux/archive/<commit>.tar.gz`
  (273590236 bytes), sha512:
  `52fd3688577634c16d9f58a698852a0e91f737ee7649519f4a15e3fd642a93cd1377ba5d17aa1a34889ee775a6655c89e56684949e213dafbaa2127670bb90ce`.
- Config de PECM30: `arch/arm64/configs/pecm30_defconfig` del mismo commit
  (no hay `pecm30-v7.3.config` en el repo rootfs; el defconfig del arbol es la
  base real).
- Config de cannong: `config-xiaomi-cannong.aarch64` (`.config` final tras
  `olddefconfig`) y `defconfig-xiaomi-cannong.base` (fragmento de defconfig).
  Cambios sobre PECM30:
  - `CONFIG_TOUCHSCREEN_EDT_FT5X06=y` (tactil FocalTech por SPI; antes `=m`).
  - `CONFIG_DRM_PANEL_BOE_NT36672C` deshabilitado (panel BOE de PECM30; el
    panel de cannong es J22 y todavia no tiene driver).
  - `CONFIG_DRM_SIMPLEDRM=y` y `CONFIG_INPUT_MATRIXKMAP=y`.
  - Ya venian de PECM30: `SPI_MT65XX=y`, `KEYBOARD_MT6779=y`,
    `KEYBOARD_MTK_PMIC=y`, `MFD_MT6360=y`, `CHARGER_MT6360=y`,
    `REGULATOR_MT6360=y`, `TYPEC_MT6360=y`, `DRM_PANFROST=y`,
    `SERIAL_8250_MT6577=y`, `MTK_PMIC_WRAP=y`, `PSTORE_RAM=y`, etc.

## DTS

- `0001-arm64-dts-mediatek-add-xiaomi-cannong.patch`: añade
  `arch/arm64/boot/dts/mediatek/mt6853-cannong.dts` y su linea en el Makefile.
- `mt6853-cannong.dts` esta tambien en esta carpeta como fuente legible.
- Datos de placa sacados de `cannong-dump/android-stock/device-tree/`:
  memoria 4 GB en `0x40000000`; reserved-memory: LK inyecta el mismo los
  mblock del volcado (`mblock-1..32` en runtime: ATF, TEE, gz, SPM, SSPM,
  MCUPM, PICACHU, pstore `0x4d010000/0xe0000` console `0x40000` pmsg
  `0x10000`, minirdump, framebuffer `0x7be80000/0x1d80000`, MD, DRDI, DPM,
  DRAMC RK0/RK1...), asi que la DTS no los declara (ver Estado v8); UFS
  `11270000.ufshci`; USB OTG; PMIC MT6359 +
  MT6360 en i2c5; panel `j22_43_03_0c,vdo` en `dsi@14013000` (reset GPIO86,
  bias GPIO137/138); tactil `focaltech,ft8719` en SPI4 (IRQ GPIO14, reset
  GPIO15); SPI4 pins confirmed against the GPL kernel: GPIO12 (MISO),
  GPIO13 (MOSI), GPIO97 (CLK), GPIO98 (CS); `simple-framebuffer` 1080x2340
  en `0x7be80000`; `&keypad` activo (8x9, single keys per group; hw0 ->
  KEY_VOLUMEUP, hw1 -> KEY_VOLUMEDOWN; power on PMIC).
- `&cam1` se deja deshabilitado y sin `port`: el dtsi apunta a labels de
  sensores que solo existen en `mt6853-pecm30.dts`.
- Compilado con `dtc`/kbuild sin errores ni warnings: `mt6853-cannong.dtb`
  (42346 bytes, sha256
  `dc81090f6d505d3da1b2514b2c365f5aaff47d6df17b4acde3b6ebd1546f9af9`).
- Estado v8 (2026-12-31): el kernel mainline arranca en el telefono
  (`7.3.0-g8011896ca913-dirty`, consola `pecm30 # ` en COM13) hasta la shell
  del initramfs. La DTS deja en `/reserved-memory` solo
  `wifi-reserve-memory@be000000` (`shared-dma-pool`, 6 MB),
  `consys-reserve-memory@bf000000` (4 MB) y el marcador vacio
  `zone-movable-cma-memory`; conserva el stub raiz
  `scp { compatible = "mediatek,scp"; status = "disabled"; };`. Los nodos
  que LK gestiona (atf, tee, gz, spm, sspm, mcupm, picachu, ramoops/pstore,
  framebuffer, md, drdi...) no se declaran: LK los inyecta como
  `mblock-<n>-<name>` tras `reserved_memory_conflict_check`; declararlos hacia
  que el chequeo abortara (v7) o desplazaba el reparto de LK. `pstore` va por
  bootargs `ramoops.mem_address=0x4d010000 ramoops.mem_size=0xe0000
  ramoops.record_size=0x1000 ramoops.console_size=0x40000
  ramoops.ftrace_size=0x1000 ramoops.pmsg_size=0x10000` en `/chosen` (el
  `mblock-18-pstore` de LK usa `mediatek,pstore`, que mainline no enlaza).
  En v8 `dmesg` confirma `ramoops: using module parameters`, `pstore: Registered
  ramoops` y los 32 `mblock-*` de LK en el FDT de runtime; Wi-Fi aun no carga
  firmware (`mediatek/mt6853/soc2_0_ram_mcu_3c_1_hdr.bin`, -2). Ver
  `experimentos.md`.
- Estado v9 (2026-12-31): DTS sin cambios respecto a v8 (mismo DTB, mismo
  sha256). El cambio de v9 es solo el parche 0002 en `simpledrm.c`. En el log,
  `panel-bias-negative`/`panel-bias-positive: disabling` a los 31,7 s apagan
  la polarizacion del panel porque los reguladores fijos no tienen consumidor
  (el panel `j22_43_03_0c,vdo` no tiene driver mainline y `mediatek-drm` no
  enlaza). Para la pantalla fisica, v10 anade `regulator-always-on` a
  `panel_pos`/`panel_neg`.
- Estado v10 (2026-12-31): unico cambio en la DTS, `regulator-always-on;` en
  `panel_pos` (GPIO137, VSP) y `panel_neg` (GPIO138, VSN); 22
  `regulator-always-on` en total; DTB 42346 bytes sha256
  `dc81090f6d505d3da1b2514b2c365f5aaff47d6df17b4acde3b6ebd1546f9af9` y parche
  0001 regenerado (859 lineas, sha256
  `5fcd44e61c8808840394bd769903a8379d541a33bbddf90458eb6aee13e1116c`). En el
  telefono `panel-bias-positive`/`panel-bias-negative` siguen `state=enabled` a
  los 46 s y a los 4 min de uptime y no hay lineas `panel-bias` en `dmesg`;
  `simpledrm`, `fb0` y `fbcon` igual que en v9. La pantalla fisica sigue negra
  del todo y `/sys/class/backlight` esta vacio: `mediatek-drm` solo anuncia
  component matches (incluido `/soc/dsi@14013000`) y no enlaza el panel
  `j22_43_03_0c,vdo`; hace falta el driver del panel J22 y el backlight
  FT8720M.

## Serie de parches (se numeran cuando existen: `0001-...patch`)

1. `0001-arm64-dts-mediatek-add-xiaomi-cannong.patch` - DTS de placa (hecho y
   regenerado en v10, 859 lineas, sha256
   `5fcd44e61c8808840394bd769903a8379d541a33bbddf90458eb6aee13e1116c`;
   compilado y probado hasta la shell del initramfs; DTS sin cambios en v9 y
   `regulator-always-on` en v10).
2. `0002-drm-simpledrm-map-System-RAM-framebuffer-via-memremap.patch` - mapea
   el framebuffer de LK con `devm_memremap(..., MEMREMAP_WB)` cuando cae en
   `System RAM` (`map non-reusable`, sin `no-map`) en vez de `devm_ioremap_wc`
   (hecho y probado en v9, 49 lineas, sha256
   `d28825366843722c17fc0dc9c0194747bbea8a91617b8132d9da8be39023f78e`; hace
   falta en el arbol antes de compilar el kernel de v9 en adelante, o el
   warning de `ioremap` y el probe -12 vuelven).
3. Panel J22: driver y secuencias on/off, backlight (pendiente; confirmar
   FT8720M en el kernel GPL de Xiaomi; LK usa `dsi_vdo_j22_43_03_0c_lcm_drv`
   y el backlight de `ft8720`). v10 ya probo `regulator-always-on` en
   `panel_pos`/`panel_neg`: la polarizacion aguanta pero la pantalla sigue
   negra; siguiente cambio, driver del panel J22 y backlight FT8720M.
4. Tactil FTS en SPI4: probar `edt-ft5x06` con `focaltech,ft8719` (pendiente en
   telefono).
5. Wi-Fi MT6631 / BT connac1x, audio MT6359, Panfrost, sensores (ver
   `docs/DRIVERS-cannong.md`).

## Como reproducir (WSL Ubuntu 24.04)

- Todo el proceso (tarball fijado, sha512, patch, config, Image.gz, DTB,
  initramfs y `boot-mainline.img`) esta en `devices/xiaomi-cannong/build.sh`.
  La copia del kernel usada en esta sesion esta en `~/cannong-build/linux`.
- A mano (esquema):

    make -C linux O=~/cannong-build/out-cannong ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- cannong_defconfig
    make -C linux O=~/cannong-build/out-cannong ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- olddefconfig
    make -C linux O=~/cannong-build/out-cannong ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- -j8 Image.gz mediatek/mt6853-cannong.dtb

## Pistas del volcado stock (fuente: `cannong-dump/android-stock/`)

- `device-tree/chosen/bootargs`: `LCM_name=dsi_vdo_j22_43_03_0c_lcm_drv`,
  `console=tty0 console=ttyS0,921600n1`, `ramoops.mem_address=0x4d010000
  ramoops.mem_size=0xe0000 ramoops.console_size=0x40000 ramoops.pmsg_size=0x10000`,
  `androidboot.boot_devices=...11270000.ufshci`.
- `device-tree/ts_focal`: `focaltech,fts`, IRQ GPIO14, reset GPIO15.
- `device-tree/dsi@14013000/panel3@0`: `j22_43_03_0c,vdo`, reset GPIO86, bias
  GPIO137/138.
- `device-tree/sound`: `mediatek,mt6853-mt6359-sound`.
- Kernel GPL para contrastar: `xiaomi-mt6853-devs/android_kernel_xiaomi_cannon` (lineage-20).
