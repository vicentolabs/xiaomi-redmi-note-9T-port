# Kernel de xiaomi-cannong

Estado: **DTS, config y build hechos en host; en el telefono solo se ha probado hasta LK (boot v1-v7)**. Nada de mainline ha arrancado en el telefono.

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
  memoria 4 GB en `0x40000000`; reserved-memory con los mblock del volcado
  (ramoops `0x4d010000/0xe0000` console `0x40000` pmsg `0x10000`, ATF, TEE, gz,
  SPM, SSPM, MCUPM, ADSP, MD, DRCP/dramc, framebuffer LK
  `0x7be80000/0x1d80000`); UFS `11270000.ufshci`; USB OTG; PMIC MT6359 +
  MT6360 en i2c5; panel `j22_43_03_0c,vdo` en `dsi@14013000` (reset GPIO86,
  bias GPIO137/138); tactil `focaltech,ft8719` en SPI4 (IRQ GPIO14, reset
  GPIO15); SPI4 pins confirmed against the GPL kernel: GPIO12 (MISO),
  GPIO13 (MOSI), GPIO97 (CLK), GPIO98 (CS); `simple-framebuffer` 1080x2340
  en `0x7be80000`; `&keypad` activo (8x9, single keys per group; hw0 ->
  KEY_VOLUMEUP, hw1 -> KEY_VOLUMEDOWN; power on PMIC).
- `&cam1` se deja deshabilitado y sin `port`: el dtsi apunta a labels de
  sensores que solo existen en `mt6853-pecm30.dts`.
- Compilado con `dtc`/kbuild sin errores ni warnings: `mt6853-cannong.dtb`
  (44837 bytes, sha256
  `09704167f109e132b7f112967d640cf6f193fd9da1da7d69f4bd6474de333253`).
- Estado v7 (2026-12-31): la DTS anade el nodo raiz
  `scp { compatible = "mediatek,scp"; status = "disabled"; };` y el nodo vacio
  `zone-movable-cma-memory` en `/reserved-memory`. Con eso LK pasa el assert de
  SCP y `mblock_sanity_check:PASS`, pero se queda en bucle en
  `reserved_memory_conflict_check:1707 failed i:6 0:1:1:1`. Entre los nodos de
  `/reserved-memory` esta `atf_reserved: atf@4ce00000 { reg = <0x0 0x4ce00000
  0x0 0x200000>; no-map; };`: el log de v7 senala ese nodo frente a la entrada 6
  (`atf-reserved`) de la lista de LK. Ver `experimentos.md`.

## Serie de parches prevista (se numeran cuando existan: `0001-...patch`)

1. `0001-arm64-dts-mediatek-add-xiaomi-cannong.patch` - DTS de placa (hecho y
   regenerado en v7, 1.056 lineas; compilado y probado hasta LK).
2. Panel J22: driver y secuencias on/off, backlight (pendiente; confirmar
   FT8719 vs FT8720M en el kernel GPL de Xiaomi).
3. Tactil FTS en SPI4: probar `edt-ft5x06` con `focaltech,ft8719` (pendiente en
   telefono).
4. Wi-Fi MT6631 / BT connac1x, audio MT6359, Panfrost, sensores (ver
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
