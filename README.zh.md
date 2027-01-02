[English](README.md) | [Español](README.es.md) | [中文](README.zh.md) | [Русский](README.ru.md) | [العربية](README.ar.md)

# 我的小米 Redmi Note 9T（cannong）上的 Cheip OS

我正在把 Cheip OS 移植到我的小米 Redmi Note 9T（`cannong`，MediaTek MT6853T）。
这是公开的工作笔记：我尝试了什么、手机给出了什么回应、还缺什么。主线内核
已经在手机上启动到 initramfs shell。mainline 的 J22 面板和 LM36273 背光驱动已绑定，面板响应 DCS，`mediatek-drm` 创建了 `fb0`（boot v13，2026-12-31）。
v18（已刷机，内核 `#9`）中 MT6853 在无 DSC 面板上跳过 DSC0，把 DITHER0 直接连到 DSI0：`FRAME_DONE` 会重新置位，没有 `commit wait timed out`，机长在物理屏幕上看到带白色背景的终端/控制台。v29（2027-01-02）中 FocalTech FT8720M 触摸驱动（补丁 `0007`）把真实固件 `focaltech_ft8720m.fw`（放在仓库外）上传到芯片 RAM，通过两项 ECC 校验并启动应用程序（chip id 0x87）；在物理屏幕上点按控制台的屏幕键盘即可响应；v30 行为相同（物理屏幕上同样确认），只把驱动诊断日志改为 `dev_dbg`。Cheip OS rootfs（H4）也已从内部 `userdata` 启动（`cheip-shell` 0.6.46、`postmarketos-ui-cheip`、`cheip-device-xiaomi-cannong` 0.1.0），目前只启动到欢迎界面（`graphical.target`，`cheip-shell.service` 处于活动状态），可通过 SSH 在 `172.16.42.1` 连接。v32（2027-01-02）中触摸驱动在 Cheip OS 内加载固件（`firmware started, chip id 87`），触摸可在 Cheip OS 界面中使用（已在物理屏幕上确认）；其他驱动在 Cheip OS 中也还不能用。GPU、Wi-Fi、音频、传感器、充电、调制解调器和 USB 数据仍待完成。
- Cheip OS：https://github.com/cheipstudio-cmyk/cheip-os
- 我的 fork：https://github.com/vicentolabs/cheip-os
- 已打开的 pull request（cannong，草稿）：https://github.com/cheipstudio-cmyk/cheip-os/pull/634
- 姊妹移植（realme Pad RMP2103，同样的工作方式）：https://github.com/vicentolabs/realme-rmp2103-port
- 提交 pull request 的文件夹：`devices/xiaomi-cannong/`
- 维护者：vicentolabs

每次在 pull request 中发布进展时，我也会同步更新本仓库中的
`devices/xiaomi-cannong/`。

## 手机

| | |
|---|---|
| 型号 | 小米 Redmi Note 9T（`M2007J22G`） |
| 代号 | `cannong`（Redmi Note 9 5G 是 `cannon`） |
| SoC | MediaTek MT6853T（Dimensity 700/720 系列）；原厂 DT：`mediatek,MT6853` |
| CPU / GPU | 2x Cortex-A76 + 6x Cortex-A55 / Mali-G57 MC2（主线使用 Panfrost） |
| 内存 / 存储 | 4 GB / 64-128 GB UFS（UFSHCI `11270000.ufshci`） |
| 屏幕 | 6.53 英寸 1080 x 2340，60 Hz；`LCM_name=dsi_vdo_j22_43_03_0c_lcm_drv`（面板 "J22"） |
| 触摸 | FocalTech `fts`，位于 SPI4（`11018000.spi4`），`/dev/input/event2`；按键 `mtk-kpd`（`event1`） |
| PMIC / 充电 | MT6359 + 副 PMIC MT6360（`mt6360_pmu_chg`），MT6359 电量计 |
| Wi-Fi / 蓝牙 | MediaTek MT6631（Wi-Fi，`soc2_0`）+ connac1x（蓝牙） |
| 摄像头 / 传感器 | HAL 中有 5 个摄像头；bmi220（加速度计/陀螺仪）、akm09918（磁力计）、MTK 光线/距离 |
| 原厂 Android | MIUI 14 Global `V14.0.4.0.SJEMIXM`，Android 12，内核 4.14.186 |
| 引导加载程序 | LK 已解锁（`unlocked: yes`，verified boot orange），`boot` 上有 Magisk 31.1 |

转储和厂商 blob 不在仓库里，位于
`D:\Documentos\CheipOS\Xiaomi Redmi Note 9T\cannong-dump\`。带证据的摘要见
[docs/HARDWARE-cannong.md](docs/HARDWARE-cannong.md)。

## 状态（2027-01-02）

| 阶段 | 状态 |
|---|---|
| Android 基线：官方 ROM、Magisk/root、ADB、日志抓取、原厂转储 | **2026-12-30 完成并验证** |
| 主线构建 | 内核 `7.3.0`（`mt6853-mainline/linux` 提交 `43bc14ae`）、配置、DTS、initramfs 和 `boot` 镜像均已在主机上编译 |
| `boot` 分区测试 | 共构建并在手机上试了 32 个镜像（v1 到 v32）；每次失败后都恢复了原厂 `boot` 备份 |
| v7（最后一次停在 LK 的尝试） | AVB、dtbo overlay、`/scp` 和内存检查通过，`mblock_sanity_check:PASS`；LK 卡在 `reserved_memory_conflict_check` |
| 主线启动（v8） | **主线内核已启动** `7.3.0-g8011896ca913-dirty`，直到 initramfs 的 `pecm30 # ` shell；控制台走 USB 串口 gadget（CDC ACM，COM13），`ramoops`/pstore 通过 bootargs 注册 |
| 显示（v18） | J22 面板和 LM36273 背光驱动已绑定：`J22 prepare`、`J22 init sequence done, err=0`、DCS power mode `0x9c`；`mediatek-drm` 创建 `fb0`（`mediatekdrmfb`，1080x2340，stride 4352），`card1-DSI-1` 为 `connected`/`enabled`。v14 把 MT6853 非 DSC VDO 时序改成与 GPL 一致；v15 和 v16 通过 I2C 读取 LM36273 寄存器并测试了 `0x0c=0x26`；v17（内核 `#8`）使用 DSC0 relay 模式，仍然灰屏并出现 `commit wait timed out`。v18（已刷机，内核 `#9`）跳过 DSC0，把 DITHER0 直接连到 DSI0（绕过 SPR0）：MMSYS `f10=1 f20=1 f2c=0 f30=1`，`DSC_CON=0x10`（只有 BYPASS），`DSI_INTSTA=0x80000790` 且没有 `BUFFER_UNDERRUN` 或 `INP_UNFINISH`，清除后 `FRAME_DONE` 会重新置位，没有 `commit wait timed out`。`fb0` 填白、亮度 2047 时，机长在物理屏幕上看到**带白色背景的终端/控制台** |
| 触摸（v29/v30） | FocalTech FT8720M SPI 驱动（补丁 `0007`）绑定并创建 `/dev/input/event3` 上的 `fts_ts`。芯片没有闪存，每次启动都处于 ROM 模式：驱动每次启动把 `focaltech_ft8720m.fw`（180.224 B，`focaltech_ts_fw_xinli3th.bin` 的副本，放在仓库外）上传到 PRAM/DRAM。v29：`fw loaded: 180224 bytes`、pram 63996、dram 4904、`ecc ok at 000000 len 63996: e656`、`ecc ok at 000000 len 4904: e785`、`firmware started, chip id 87`、`fw task done`；在物理屏幕上点按屏幕键盘可以正常响应。v30 行为相同，物理屏幕上同样确认：只是诊断日志改为 `dev_dbg`，probe 不再读取芯片或固件，并修正了 Kconfig 说明。抓取在 `capturas/v29-serial/`、`capturas/v29-touch/` 和 `capturas/v30-serial/` |
| Cheip OS（H4） | **启动到欢迎界面；v32 中触摸在 Cheip OS 内可用**（2027-01-02，还没有照片）：`cheip-shell-0.6.46-r0`、`postmarketos-ui-cheip-0.6.46-r0` 和 `cheip-device-xiaomi-cannong-0.1.0-r0` 安装在内部 `userdata`；启动到 `graphical.target`，`cheip-shell.service` 处于活动状态，可通过 SSH 连接 `user@172.16.42.1`。v32（`boot-cheip-v32.img`，v30 内核）：`FocalTech FT8720M touchscreen ready`、16.1 秒时 `firmware started, chip id 87`、`fts_ts` 位于 `/dev/input/event3`、IRQ 28 `fts_ts`；机长确认触摸在 Cheip OS 中于物理屏幕上响应。其他驱动在 Cheip OS 中也还不能用。抓取在 `capturas/h4-rootfs/`、`capturas/h4-serial/`、`capturas/v31-cheip-serial/` 和 `capturas/v32-cheip-serial/` |
| GPU、Wi-Fi、蓝牙、音频、传感器、充电、调制解调器、USB 数据…… | 待完成 |
每次尝试一行记录的日志是 [experimentos.md](experimentos.md)。简要来说：

- v1 和 v2：第一批镜像，`dtb` 字段是原始 FDT，也没有 AVB footer；ADB 没有回来，抓到的 pstore 只有原厂 Android 的内容。
- v3：改用 DT 表；LK 能读表，但 AVB 拒绝镜像（没有 AVB footer，`avb_ret = 6`）。
- v4：加入 AVB footer 和原厂 vbmeta；AVB 通过，但 FDT 中没有空闲间隙，LK 无法创建 `/firmware`。
- v5：加入间隙并重排 strings；dtbo overlay 失败，因为 DTB 没有 `/__symbols__`。
- v6：生成 62 个 stub 节点和 `__symbols__`；overlay 通过，但因为没有 `mediatek,scp` 节点，LK 在 `mt_boot.c:1120` 中止。
- v7：加入禁用的 `scp` stub 和 `zone-movable-cma-memory` 节点；这些检查通过，`mblock_sanity_check:PASS`，然后 LK 在 `reserved_memory_conflict_check:1707 failed i:6 0:1:1:1` 处死循环。
- v8：从 DTS 中删除了 LK 自己会注入的所有 `/reserved-memory` 节点（LK 在其检查之后以 `mblock-<n>-<name>` 添加它们），并通过 bootargs 传入 `ramoops.*`。手机枚举出 USB CDC ACM + ECM gadget，initramfs shell 在 COM13 上响应，内核日志显示 LK 的 32 个 `mblock-*` 节点、`ramoops`/pstore 已注册、UFS 正常工作。Wi-Fi 仍缺固件（`mediatek/mt6853/soc2_0_ram_mcu_3c_1_hdr.bin`）。
- v9：只改 `drivers/gpu/drm/sysfb/simpledrm.c` 一处：当 framebuffer 位于 `System RAM` 内（LK 以 `map non-reusable` 保留，没有 `no-map`，因此在线性映射中）时，用 `devm_memremap(..., MEMREMAP_WB)` + `iosys_map_set_vaddr` 代替 arm64 拒绝在 RAM 上使用的 `devm_ioremap_wc`。`simpledrm` 绑定成功，`fb0`/`fbcon`（1080x2340，135x146）和 `/dev/dri/card0` 存在；物理屏幕仍待确认，因为 31.7 秒时内核关闭 `panel-bias-positive`/`panel-bias-negative`（没有 J22 面板驱动，所以没有使用者）。
- v10：DTS 中只改一处：给 `panel_pos`（GPIO137，VSP）和 `panel_neg`（GPIO138，VSN）加上 `regulator-always-on`。两个偏置稳压器在 31.7 秒（v9 关闭它们的时刻）之后仍保持 `state=enabled`，到 4 分钟 uptime 时依然如此；`simpledrm`、`fb0` 和 `fbcon` 与 v9 一样正常，没有错误。物理屏幕仍然完全黑屏，`/sys/class/backlight` 为空：偏置被关闭并不是唯一原因，因为 mainline 既没有 J22 面板（`j22_43_03_0c,vdo`；`mediatek-drm` 只打印 component match，从未绑定 `dsi@14013000`）的驱动，也没有 FT8720M 背光驱动。
- v11：首次移植 J22 面板和 LM36273 背光驱动。`lm36273-backlight 7-0011` 绑定（`LM36273 bias up, backlight at 2047/2047`），`mediatek-drm` 绑定 DSI 并创建 `fb0: mediatekdrmfb` 1080x2340；`card1-DSI-1` 为 `connected`/`enabled`。该版驱动没有自己的日志；物理结果未记录。
- v12：J22 驱动打印 `J22 prepare`、`J22 init sequence done, err=0` 和 DCS power mode `0x9c`；`DSI_TXRX_CTRL=0x0001007C`（DIS_EOT 置位）。`fb0`/DRM 已激活（`plane[37]` 使用 fbcon fb 1080x2340 pitch 4352，CRTC `active=1`），但 DSI IRQ 计数在 2 秒内仍为 9；fb 填充和亮度修改都能接受。物理结果未记录。
- v13：相对 v12 唯一的内核改动：`DSI_TXRX_CTRL=0x0001003C`（清除 DIS_EOT，启用 EOT，与 GPL 的 `MIPI_DSI_MODE_EOT_PACKET` 一致）。启动过程相同，面板响应，`fb0` 和 DRM 激活；向 `/dev/fb0` 写入白色、亮度 2047 都能接受，DRM `enabled connected`。机长看到均匀灰色、无图像、亮度无变化。
- v14：已通过 fastboot 刷机（`product: cannong`）；内核 `#7 SMP PREEMPT Thu Dec 31 17:30:25 CET 2026`。新补丁 `0005-drm-mediatek-mtk-dsi-mt6853-use-vendor-vdo-timing.patch`：MT6853 非 DSC 的水平字节按 4 对齐，不减去 D-PHY 周期，并且不改写 `DSI_HSTX_CKL_WC`，与 GPL MT6853 一致。抓取确认 `HSA_WC=0x2C`，`HBP_WC=0x38`，`HFP_WC=0x14C`，`HSTX_CKL_WC=0x00010000`；`fb0` 白色填充和亮度 0/2047 都能接受，DRM `enabled connected`，偏置 `enabled`。机长仍然看到**均匀灰色，无图像**。抓取在 `capturas/v14-serial/`，详情在 `experimentos.md`。
- v15：再次刷入 v14（内核 `#7`），initramfs 里有 I2C 工具。`fb0` 为白色时，机长在亮度 2047、0 和再次 2047 时都看到均匀灰色。`i2cget` 读取 i2c7@0x11 上的 LM36273：`REV=0x05`、`BC1=0x60`、`BC2=0xcd`、`BL_ENABLE=0x17`、`BIAS_CONF1=0x9e`、`BIAS_CONF2=0x11`、`VPOS/VNEG=0x1e`、`OPTION1=0x26`、`OPTION2=0x75`；亮度 2047 时为 `BB_LSB/MSB=0x01/0xf3`，亮度 0 时为 `0x00/0x00`，`BC2=0xcd`。那次抓取时 `fb0_blank=4`。抓取在 `capturas/v15-lm36273/`，详情在 `experimentos.md`。
- v16：在 v14 上测试 `0x0c=0x26`（`i2cset -f -y 7 0x11 0x0c 0x26 b`），亮度为 2047 和 0，`fb0` 为白色且 `blank=0`。寄存器读回 `0x26`，屏幕在 2047、0 和再次 2047 时仍是均匀灰色。同一次会话读取的 Android 日志给出的 LM36273 数值相同，只有 `0x0c=0x26` 和亮度 2047 时的 `BB_LSB/MSB=0x07/0xf0` 不同。抓取在 `capturas/v16-mainline-0c26/`，Android 对比在 `experimentos.md`。
- v17：新补丁 `0006-drm-mediatek-mtk-dsc-use-relay-mode-when-mt6853-panel-has-no-dsc.patch`：对于没有 `dsc` 的 `mt6853_dsc`（J22 面板），`mtk_dsc_config()` 只写 `DSC_RELAY`（第 5 位），`mtk_dsc_start()` 不写 `DSC_EN`；PECM30 带 DSC 的路径不变。通过 fastboot 刷机（内核 `#8`）：`DSC_CON=0x00000030`，`DSC_SHADOW=0x40`，`DSI_INTSTA=0x80005790`（busy、`BUFFER_UNDERRUN`、`INP_UNFINISH`），`dmesg` 现在出现 DSI-1 的 `commit wait timed out` 和 `sync_state() pending due to 14012000.dsc`。`fb0` 白色填充和亮度 2047 都能接受，但机长仍然看到**均匀灰色，无图像**。抓取在 `capturas/v17-dsc-relay/`，详情在 `experimentos.md`。
- v18：新补丁 `0006-drm-mediatek-mt6853-route-non-dsc-panels-directly-dither-to-dsi.patch`，替换 v17 的 relay 补丁（撤销 `mtk_ddp_comp.c` 中的改动）。对于 MT6853 上没有 DSC 的面板，`mtk_crtc.c` 里的 `mtk_crtc_bypass_dsc()` 在 `hw_init`/`hw_fini` 中跳过 DSC0，把 DITHER0 直接连到 DSI0，并在 `mt6853-mmsys.h` 中加入直接路由（DITHER0 -> 绕过 SPR0 -> DSI0：`0xf20=BIT(0)`、`0xf2c=0`、`0xf10=BIT(0)`、`0xf30=1`）；带 DSC 的 PECM30 和 MT8195 不变。通过 fastboot 刷机（内核 `#9`）：`DSC_CON=0x10`，`DSI_INTSTA=0x80000790`，清除后 `FRAME_DONE` 会重新置位，没有 `commit wait timed out`；`fb0` 填白、亮度 2047 时，机长在物理屏幕上看到**带白色背景的终端/控制台**。抓取在 `capturas/v18-serial/`，详情在 `experimentos.md`。
- v19：新补丁 `0007-input-focaltech-add-ft8720m-spi-driver.patch`（FocalTech FT8720M/FT8719 SPI 驱动，读取 `focaltech_ft8720m.fw`，pram 63996 B、dram 4904 B）；`build.sh` 应用 `0001` 到 `0007`，DTS 加入 CS 时序、`vdd-supply = <&mt6360_ldo2>` 以及 LDO2 `VTP` 2.8 V always-on。用 fastboot 刷入（内核 `#10`）：驱动绑定并创建 `/dev/input/event3` 上的 `fts_ts`，ROM bootloader 有回应（`0x87 0x20`），但没有固件时 chip id 为 `0xef`，没有事件。抓取在 `capturas/v19-tactil/`，详见 `experimentos.md`。
- v20：同一内核 `#10` 和 `Image-v19.gz`；v20 initramfs 带 `lib/firmware/focaltech_ft8720m.fw`（180.224 B，`focaltech_ts_fw_xinli3th.bin` 的副本，放在仓库外）。用 fastboot 刷入：固件加载（`fw loaded: 180224 bytes`、pram 63996、dram 4904、ECC OK、`firmware started, chip id 87`、`fw task done`），触摸和滑动时 `/dev/input/event3` 收到事件。抓取在 `capturas/v20-tactil/`，详见 `reportes/2027-01-02-tactil.md`。
- v21：带 SPI 状态跟踪的触摸驱动版本：写 `0x55` 返回状态 `03`，所有读都返回 `0b`，boot id `00 00`，probe 失败（`-ENODEV: FocalTech FT8720M not found`），`spi4.0` 没有驱动。抓取在 `capturas/v21-serial/`。
- v22：加入更多传输跟踪（速度、tx、rx）；读到的仍是空白数据和同样的 `-ENODEV`。抓取在 `capturas/v22-serial/`。
- v23：驱动通过 ROM bootloader 识别到芯片（`boot id 87 20`），但应用寄存器仍为 `0xef`，probe 一直等到 `-ETIMEDOUT: touch firmware did not start`（probe -110）。抓取在 `capturas/v23-serial/`。
- v24：probe 不再要求固件启动：驱动绑定，创建 `/dev/input/event3` 上的 `fts_ts`，`firmware 0xef`，没有事件。抓取在 `capturas/v24-serial/`。
- v25：驱动加入通过 ROM bootloader 上传固件到 RAM（PRAM/DRAM，带 ECC）的功能，读取 `focaltech_ft8720m.fw`；配置中带有 `CONFIG_EXTRA_FIRMWARE="focaltech_ft8720m.fw"` 和一个示例文件；抓取只有 postmarketOS 调试 shell，pstore 为空。抓取在 `capturas/v25-pstore/`。
- v26 / v26b：15 秒后的固件任务找不到文件（`Direct firmware load for focaltech_ft8720m.fw failed with error -2`）。抓取在 `capturas/v26b-serial/`。
- v27：把示例固件（131.072 B）加入 initramfs：上传开始（`fw loaded: 131072 bytes`、pram 123464、dram 16022），但 ECC 不匹配（`host ffa9 tp 16ea`），上传失败，返回 -5。抓取在 `capturas/v27-serial/`。
- v28：用示例固件在更小的块上探测 ECC，多数为 `DIFF`；上传失败，返回 -5。抓取在 `capturas/v28-serial/`。
- v29：真实固件 `focaltech_ft8720m.fw`（180.224 B，`focaltech_ts_fw_xinli3th.bin` 的副本，放在仓库外）：`fw loaded: 180224 bytes`、pram 63996、dram 4904、ECC OK（`e656`、`e785`）、`firmware started, chip id 87`、`fw task done`；在物理屏幕上点按屏幕键盘可以正常响应。抓取在 `capturas/v29-serial/` 和 `capturas/v29-touch/`。
- v30：行为与 v29 相同（物理屏幕上同样确认）；只是驱动诊断日志改为 `dev_dbg`，probe 不再读取芯片或固件，并修正了 Kconfig 说明。通过 fastboot 刷入（内核 `#11`）：`FocalTech FT8720M touchscreen ready`、16.1 秒时 `firmware started, chip id 87`、`fts_ts` 位于 `/dev/input/event3`、IRQ 28 `fts_ts`。抓取在 `capturas/v30-serial/`。
- v31：使用 v30 内核启动 Cheip OS（`boot-cheip-v31.img`，sha256 `2b566b713d2b1893a8a732dde372b685f08e3f000035800dbfb27c8b2034856e`）：systemd 到达 `graphical.target`，`cheip-shell.service` 处于活动状态，但触摸驱动在 15.8 秒时请求 `focaltech_ft8720m.fw`，此时 rootfs 尚未挂载。pmOS initramfs 在启动时把 `firmware_class.path` 设为 `/lib/firmware/postmarketos`，而 `pmos.debug-shell` 的等待推迟了 rootfs 挂载，因此请求失败并返回 `-2`。抓取在 `capturas/v31-cheip-serial/`。
- v32：内核和 DTB 与 v31 相同；唯一变化是 initramfs 在 `/lib/firmware/postmarketos/` 中带有 `focaltech_ft8720m.fw`（rootfs 的 `/usr/lib/firmware/postmarketos/` 中也有）。`boot-cheip-v32.img` sha256 `7d282fa999db47f02a299c842edd74fe7839e7684f88a8d3022f1e42288c3b2d`。在 Cheip OS 内：`FocalTech FT8720M touchscreen ready`、16.1 秒时 `firmware started, chip id 87`、`fts_ts` 位于 `/dev/input/event3`、IRQ 28 `fts_ts`（点按后计数从 3 增加到 18）；机长确认触摸在 Cheip OS 中于物理屏幕上可用。抓取在 `capturas/v32-cheip-serial/`。

这里不发布任何 `boot` 镜像。抓取、镜像和备份都在本地，git 已忽略。

## 参考资料

- [docs/INVESTIGACION.md](docs/INVESTIGACION.md)：收集的资料以及各自的用途。
- [docs/PLAN.md](docs/PLAN.md)：移植阶段和每次尝试可衡量的标准。
- [docs/BUCLE.md](docs/BUCLE.md)：Android+Magisk -> 构建 -> fastboot -> 日志 的循环。
- [docs/HARDWARE-cannong.md](docs/HARDWARE-cannong.md)：带证据的硬件表。
- [docs/DRIVERS-cannong.md](docs/DRIVERS-cannong.md)：驱动矩阵（原厂 4.14 对比 mt6853-mainline）。
- [experimentos.md](experimentos.md)：v1 到 v32 的尝试、根因和证据。
- [devices/xiaomi-cannong/](devices/xiaomi-cannong/)：cheip-os pull request 用的文件夹。
- [reportes/](reportes/)：每次工作的记录（先看 [2026-12-30-kernel.md](reportes/2026-12-30-kernel.md)）。
- [docs/PROMPT-DOCUMENTACION.md](docs/PROMPT-DOCUMENTACION.md)：cannong 的文档模板，包括这个公开仓库里不能出现的内容。

## 内核

来自 https://github.com/mt6853-mainline/linux 的主线内核，固定在提交
`43bc14ae190f2fc181113e4f1fd594b937bb24f9`（分支 `pecm30-v7.3`）。该提交的
tarball 的 sha512 是
`52fd3688577634c16d9f58a698852a0e91f737ee7649519f4a15e3fd642a93cd1377ba5d17aa1a34889ee775a6655c89e56684949e213dafbaa2127670bb90ce`。
`devices/xiaomi-cannong/build.sh` 在构建前校验它；详情见
[devices/xiaomi-cannong/kernel/README.md](devices/xiaomi-cannong/kernel/README.md)。

## 工具

- 只读，已在手机上验证：`bash tools/estado.sh`、`bash tools/leer-pstore.sh`、`bash tools/capturar-logs.sh`。
- `bash tools/construir-boot.sh <salida.img>`：在主机上生成 boot 镜像（DT 表、dtbo stubs、来自原厂 `boot.img` 的 AVB footer）。用来生成 v1 到 v32。
- `tools/captura-v14-serial.sh` 和 `tools/captura-lm36273-i2c.sh`：通过 COM13 粘贴到 shell 的脚本，用于 v14 到 v17 的抓取（fb0 白色填充、亮度、DSI 和 LM36273 寄存器）。
- `bash tools/probar-boot.sh <imagen.img> --si`：草稿，尚未执行（会写入 `boot`：只由机长在同意后执行）。
- `bash devices/xiaomi-cannong/build.sh`：在主机上复现固定版本的内核、initramfs 和 `boot-mainline.img`。

## 仓库结构

| 路径 | 内容 |
|---|---|
| `README*.md` | 本文件的英文、西班牙文、中文、俄文和阿拉伯文版本 |
| `devices/xiaomi-cannong/` | cheip-os pull request 用的文件夹 |
| `devices/xiaomi-cannong/kernel/` | DTS、配置、补丁 `0001-...` 到 `0007-...` 以及内核说明 |
| `devices/xiaomi-cannong/build.sh` | 可复现的主机构建 |
| `docs/` | 调研、计划、循环、硬件和驱动说明 |
| `reportes/` | 每次工作的记录 |
| `tools/` | 只读抓取脚本和 boot 镜像打包脚本 |

## 许可证

GPL-3.0-or-later，与 Cheip OS 相同。见 [LICENSE](LICENSE)。
