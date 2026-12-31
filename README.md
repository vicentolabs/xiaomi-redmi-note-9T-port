[English](README.md) | [Español](README.es.md) | [中文](README.zh.md) | [Русский](README.ru.md) | [العربية](README.ar.md)

# Cheip OS on my Xiaomi Redmi Note 9T (cannong)

I am porting Cheip OS to my Xiaomi Redmi Note 9T (`cannong`, MediaTek MT6853T).
This is my public work notebook: what I try, what the phone answers and what
is still missing. The mainline kernel already boots on the phone up to the
initramfs shell; `simpledrm` creates `fb0`/fbcon and the panel bias stays
enabled (boot v10, 2026-12-31), but the physical screen is still black because
mainline has no driver for the J22 panel or its FT8720M backlight. Wi-Fi, USB
network and Cheip OS itself are still pending.

- Cheip OS: https://github.com/cheipstudio-cmyk/cheip-os
- My fork: https://github.com/vicentolabs/cheip-os
- Sibling port (realme Pad RMP2103, same way of working): https://github.com/vicentolabs/realme-rmp2103-port
- Folder for the pull request: `devices/xiaomi-cannong/`
- Maintainer: vicentolabs

## The phone

| | |
|---|---|
| Model | Xiaomi Redmi Note 9T (`M2007J22G`) |
| Codename | `cannong` (the Redmi Note 9 5G is `cannon`) |
| SoC | MediaTek MT6853T (Dimensity 700/720 family); stock DT: `mediatek,MT6853` |
| CPU / GPU | 2x Cortex-A76 + 6x Cortex-A55 / Mali-G57 MC2 (Panfrost in mainline) |
| RAM / storage | 4 GB / 64-128 GB UFS (UFSHCI `11270000.ufshci`) |
| Screen | 6.53" 1080 x 2340, 60 Hz; `LCM_name=dsi_vdo_j22_43_03_0c_lcm_drv` (panel "J22") |
| Touch | FocalTech `fts` on SPI4 (`11018000.spi4`), `/dev/input/event2`; keys `mtk-kpd` (`event1`) |
| PMIC / charging | MT6359 + sub-PMIC MT6360 (`mt6360_pmu_chg`), MT6359 fuel gauge |
| Wi-Fi / BT | MediaTek MT6631 (Wi-Fi, `soc2_0`) + connac1x (BT) |
| Cameras / sensors | 5 cameras in the HAL; bmi220 (accel/gyro), akm09918 (magnetometer), MTK light/proximity |
| Stock Android | MIUI 14 Global `V14.0.4.0.SJEMIXM`, Android 12, kernel 4.14.186 |
| Bootloader | LK unlocked (`unlocked: yes`, verified boot orange), Magisk 31.1 on `boot` |

The dumps and vendor blobs live **outside the repository**, in
`D:\Documentos\CheipOS\Xiaomi Redmi Note 9T\cannong-dump\`. The summary with
evidence is in [docs/HARDWARE-cannong.md](docs/HARDWARE-cannong.md).

## Status (2026-12-31)

| Step | State |
|---|---|
| Android baseline: stock ROM, Magisk/root, ADB, log capture, stock dump | **done and tested** on 2026-12-30 |
| Mainline build | kernel `7.3.0` (`mt6853-mainline/linux` commit `43bc14ae`), config, DTS, initramfs and `boot` images built on host |
| Tests in the `boot` partition | 10 images tried in the phone (v1 to v10); after each failed attempt I restored the stock `boot` backup |
| v7 (last attempt stopped in LK) | AVB, dtbo overlay, `/scp` and memory checks pass, `mblock_sanity_check:PASS`; LK loops in `reserved_memory_conflict_check` |
| Mainline boot (v8) | **boots the mainline kernel** `7.3.0-g8011896ca913-dirty` up to the `pecm30 # ` shell of the initramfs; console over the USB serial gadget (CDC ACM, COM13), `ramoops`/pstore registered through bootargs |
| Display (v10) | `simpledrm` binds to the framebuffer LK reserves (`0x7be80000/0x1d80000`, `map non-reusable`) and creates `fb0`/`fbcon` 135x146 and `/dev/dri/card0`; `regulator-always-on` keeps `panel-bias-positive`/`panel-bias-negative` in `state=enabled` (checked at 46 s and 4 min uptime), but the physical screen is totally black and `/sys/class/backlight` is empty: mainline has no driver for the `j22_43_03_0c,vdo` panel (`mediatek-drm` does not bind `dsi@14013000`) and no backlight driver |
| Rootfs, display, touch, GPU, Wi-Fi, USB network, Cheip shell... | pending |

The log with one row per attempt is [experimentos.md](experimentos.md). In short:

- v1 and v2: first images, with a raw FDT in the `dtb` field and no AVB footer; ADB did not return and the captured pstore was only from stock Android.
- v3: DT table; LK reads the table but AVB rejects the image (no AVB footer, `avb_ret = 6`).
- v4: AVB footer and stock vbmeta added; AVB passes, but LK cannot create `/firmware` because the FDT has no free gap.
- v5: gap and string relocation added; the dtbo overlay fails because the DTB has no `/__symbols__`.
- v6: 62 stub nodes and `__symbols__` generated; the overlay passes and LK stops at `mt_boot.c:1120` because there is no `mediatek,scp` node.
- v7: disabled `scp` stub and `zone-movable-cma-memory` node added; those checks pass, `mblock_sanity_check:PASS`, and LK loops forever at `reserved_memory_conflict_check:1707 failed i:6 0:1:1:1`.
- v8: removed from the DTS every `/reserved-memory` node that LK injects (LK adds them itself as `mblock-<n>-<name>` after its check) and passes `ramoops.*` through bootargs. The phone enumerates a USB CDC ACM + ECM gadget, the initramfs shell answers on COM13 and the kernel log shows the 32 `mblock-*` nodes from LK, `ramoops`/pstore registered and UFS working. Wi-Fi still misses its firmware (`mediatek/mt6853/soc2_0_ram_mcu_3c_1_hdr.bin`).
- v9: one change in `drivers/gpu/drm/sysfb/simpledrm.c`: when the framebuffer is inside `System RAM` (LK reserves it `map non-reusable`, without `no-map`, so it is in the linear map), use `devm_memremap(..., MEMREMAP_WB)` + `iosys_map_set_vaddr` instead of `devm_ioremap_wc`, which arm64 refuses on RAM. `simpledrm` binds, `fb0`/`fbcon` (1080x2340, 135x146) and `/dev/dri/card0` exist; the physical screen is pending confirmation because at 31.7 s the kernel disables `panel-bias-positive`/`panel-bias-negative` (regulators without a consumer since there is no J22 panel driver).
- v10: one change in the DTS: `regulator-always-on` on `panel_pos` (GPIO137, VSP) and `panel_neg` (GPIO138, VSN). Both bias rails stay `state=enabled` past 31.7 s (the point where v9 disabled them) and for at least 4 minutes of uptime; `simpledrm`, `fb0` and `fbcon` work as in v9 with no errors. The physical screen is still totally black and `/sys/class/backlight` is empty: the bias cut was not the only cause, because mainline has no driver for the J22 panel (`j22_43_03_0c,vdo`; `mediatek-drm` only logs component matches and never binds `dsi@14013000`) and no driver for the FT8720M backlight.

No `boot` image is distributed here. The captures, images and backups are
local and ignored by git.

## Where to look

- [docs/INVESTIGACION.md](docs/INVESTIGACION.md): sources collected and what each one gives.
- [docs/PLAN.md](docs/PLAN.md): port phases and the measurable criterion of each attempt.
- [docs/BUCLE.md](docs/BUCLE.md): the loop Android+Magisk -> build -> fastboot -> logs.
- [docs/HARDWARE-cannong.md](docs/HARDWARE-cannong.md): hardware sheet with evidence.
- [docs/DRIVERS-cannong.md](docs/DRIVERS-cannong.md): driver matrix (stock 4.14 vs mt6853-mainline).
- [experimentos.md](experimentos.md): attempts v1 to v10, root cause and evidence of each one.
- [devices/xiaomi-cannong/](devices/xiaomi-cannong/): folder for the cheip-os pull request.
- [reportes/](reportes/): session notes (start with [2026-12-30-kernel.md](reportes/2026-12-30-kernel.md)).
- [docs/PROMPT-DOCUMENTACION.md](docs/PROMPT-DOCUMENTACION.md): documentation template for cannong, including what must not appear in this public repo.

## Kernel

Mainline kernel from https://github.com/mt6853-mainline/linux, pinned to commit
`43bc14ae190f2fc181113e4f1fd594b937bb24f9` (branch `pecm30-v7.3`). The tarball
of that commit has sha512
`52fd3688577634c16d9f58a698852a0e91f737ee7649519f4a15e3fd642a93cd1377ba5d17aa1a34889ee775a6655c89e56684949e213dafbaa2127670bb90ce`.
`devices/xiaomi-cannong/build.sh` checks it before building; details are in
[devices/xiaomi-cannong/kernel/README.md](devices/xiaomi-cannong/kernel/README.md).

## Tools

- Read-only, tested on the phone: `bash tools/estado.sh`, `bash tools/leer-pstore.sh`, `bash tools/capturar-logs.sh`.
- `bash tools/construir-boot.sh <output.img>`: builds the boot image on host (DT table, dtbo stubs, AVB footer from a stock `boot.img`). Used for v1 to v10.
- `bash tools/probar-boot.sh <image.img> --si`: draft, not executed (writes to `boot`: only the captain and with approval).
- `bash devices/xiaomi-cannong/build.sh`: reproduces the pinned kernel, initramfs and `boot-mainline.img` on host.

## Layout

| Path | Content |
|---|---|
| `README*.md` | This file in English, Spanish, Chinese, Russian and Arabic |
| `devices/xiaomi-cannong/` | Folder for the cheip-os pull request |
| `devices/xiaomi-cannong/kernel/` | DTS, config, patches `0001-...patch` and `0002-...patch` and kernel notes |
| `devices/xiaomi-cannong/build.sh` | Reproducible host build |
| `docs/` | Research, plan, loop, hardware and driver notes |
| `reportes/` | Session notes |
| `tools/` | Read-only capture scripts and the boot image builder |

## License

GPL-3.0-or-later, same as Cheip OS. See [LICENSE](LICENSE).
