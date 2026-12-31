[English](README.md) | [Español](README.es.md) | [中文](README.zh.md) | [Русский](README.ru.md) | [العربية](README.ar.md)

# 我的小米 Redmi Note 9T（cannong）上的 Cheip OS

我正在把 Cheip OS 移植到我的小米 Redmi Note 9T（`cannong`，MediaTek MT6853T）。
这是公开的工作笔记：我尝试了什么、手机给出了什么回应、还缺什么。主线内核
已经在手机上启动到 initramfs shell；`simpledrm` 创建了 `fb0`/fbcon，面板偏置稳压器保持开启（boot v10，2026-12-31），
但物理屏幕仍然是黑的，因为 mainline 没有 J22 面板驱动和 FT8720M 背光驱动；Wi-Fi、USB 网络和 Cheip OS 本身仍待完成。

- Cheip OS：https://github.com/cheipstudio-cmyk/cheip-os
- 我的 fork：https://github.com/vicentolabs/cheip-os
- 姊妹移植（realme Pad RMP2103，同样的工作方式）：https://github.com/vicentolabs/realme-rmp2103-port
- 提交 pull request 的文件夹：`devices/xiaomi-cannong/`
- 维护者：vicentolabs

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

## 状态（2026-12-31）

| 阶段 | 状态 |
|---|---|
| Android 基线：官方 ROM、Magisk/root、ADB、日志抓取、原厂转储 | **2026-12-30 完成并验证** |
| 主线构建 | 内核 `7.3.0`（`mt6853-mainline/linux` 提交 `43bc14ae`）、配置、DTS、initramfs 和 `boot` 镜像均已在主机上编译 |
| `boot` 分区测试 | 在手机上试了 10 个镜像（v1 到 v10）；每次失败后都恢复了原厂 `boot` 备份 |
| v7（最后一次停在 LK 的尝试） | AVB、dtbo overlay、`/scp` 和内存检查通过，`mblock_sanity_check:PASS`；LK 卡在 `reserved_memory_conflict_check` |
| 主线启动（v8） | **主线内核已启动** `7.3.0-g8011896ca913-dirty`，直到 initramfs 的 `pecm30 # ` shell；控制台走 USB 串口 gadget（CDC ACM，COM13），`ramoops`/pstore 通过 bootargs 注册 |
| 显示（v10） | `simpledrm` 绑定 LK 保留的 framebuffer（`0x7be80000/0x1d80000`，`map non-reusable`），创建 `fb0`/`fbcon` 135x146 和 `/dev/dri/card0`；`regulator-always-on` 让 `panel-bias-positive`/`panel-bias-negative` 保持 `state=enabled`（46 秒和 4 分钟 uptime 时都检查过），但物理屏幕仍然完全黑屏，`/sys/class/backlight` 为空：mainline 没有 `j22_43_03_0c,vdo` 面板驱动（`mediatek-drm` 不绑定 `dsi@14013000`），也没有背光驱动 |
| rootfs、显示、触摸、GPU、Wi-Fi、USB 网络、Cheip shell…… | 待完成 |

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

这里不发布任何 `boot` 镜像。抓取、镜像和备份都在本地，git 已忽略。

## 参考资料

- [docs/INVESTIGACION.md](docs/INVESTIGACION.md)：收集的资料以及各自的用途。
- [docs/PLAN.md](docs/PLAN.md)：移植阶段和每次尝试可衡量的标准。
- [docs/BUCLE.md](docs/BUCLE.md)：Android+Magisk -> 构建 -> fastboot -> 日志 的循环。
- [docs/HARDWARE-cannong.md](docs/HARDWARE-cannong.md)：带证据的硬件表。
- [docs/DRIVERS-cannong.md](docs/DRIVERS-cannong.md)：驱动矩阵（原厂 4.14 对比 mt6853-mainline）。
- [experimentos.md](experimentos.md)：v1 到 v10 的尝试、根因和证据。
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
- `bash tools/construir-boot.sh <salida.img>`：在主机上生成 boot 镜像（DT 表、dtbo stubs、来自原厂 `boot.img` 的 AVB footer）。用来生成 v1 到 v10。
- `bash tools/probar-boot.sh <imagen.img> --si`：草稿，尚未执行（会写入 `boot`：只由机长在同意后执行）。
- `bash devices/xiaomi-cannong/build.sh`：在主机上复现固定版本的内核、initramfs 和 `boot-mainline.img`。

## 仓库结构

| 路径 | 内容 |
|---|---|
| `README*.md` | 本文件的英文、西班牙文、中文、俄文和阿拉伯文版本 |
| `devices/xiaomi-cannong/` | cheip-os pull request 用的文件夹 |
| `devices/xiaomi-cannong/kernel/` | DTS、配置、补丁 `0001-...patch` 和 `0002-...patch` 以及内核说明 |
| `devices/xiaomi-cannong/build.sh` | 可复现的主机构建 |
| `docs/` | 调研、计划、循环、硬件和驱动说明 |
| `reportes/` | 每次工作的记录 |
| `tools/` | 只读抓取脚本和 boot 镜像打包脚本 |

## 许可证

GPL-3.0-or-later，与 Cheip OS 相同。见 [LICENSE](LICENSE)。
