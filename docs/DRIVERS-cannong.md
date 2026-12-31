# Matriz de drivers de cannong (kernel 4.14 de Xiaomi vs mt6853-mainline)

Estado: borrador de trabajo (2026-12-30). Nada de esta lista esta probado en
el telefono en mainline. Base mainline: `mt6853-mainline/linux`, rama
`pecm30-v7.3`, commit `43bc14ae190f2fc181113e4f1fd594b937bb24f9`.

Evidencia: `cannong-dump/android-stock/` (volcado stock, fuera del repo) y el
arbol mainline clonado en WSL (`/home/cheip/cannong/linux`).

| Bloque | Kernel stock 4.14 (evidencia) | mt6853-mainline / mainline | Que toca |
|---|---|---|---|
| Pantalla (panel J22) | `LCM_name=dsi_vdo_j22_43_03_0c_lcm_drv`; nodo stock `dsi@14013000/panel3@0` compatible `j22_43_03_0c,vdo`; reset GPIO86, bias GPIO137/138; firmware vendor `FT8719_J22_TestINI.ini`, `FT8720M_J22_TestINI.ini`; driver GPL en `xiaomi-mt6853-devs/android_kernel_xiaomi_cannon` | `drivers/gpu/drm/mediatek` + `drivers/gpu/drm/panel/panel-boe-nt36672c.c`, `panel-ebbg-ft8719.c`; no hay driver J22 | **Portar** driver del panel (secuencias DCS on/off y backlight) desde el kernel GPL. Para el primer arranque: `simple-framebuffer` a `0x7be80000` (mblock-20). |
| Backlight | PWM/LEDs del DSI (`disp_pwm0@1100e000`, `disp_leds`) | `pwm` MTK + driver de panel | **Adaptar** cuando exista el driver del panel. |
| Tactil | `focaltech,fts` en SPI4 `11018000.spi4`, `touch_spi@0` 4 MHz; IRQ GPIO14, reset GPIO15; `/dev/input/event2` | `drivers/input/touchscreen/edt-ft5x06.c` soporta `focaltech,ft8719`; SPI `mediatek,mt6765-spi` en `drivers/spi/spi-mt65xx.c` | **Adaptar** (posible si el IC es FT8719; confirmar FT8719 vs FT8720M). Ya en el DTS de cannong. |
| Teclas | `mtk-kpd`, `/dev/input/event1`; power en PMIC (`pmic` keys). Keymap confirmado contra dump stock (kp@10010000) y kernel GPL: hw0 -> KEY_VOLUMEUP, hw1 -> KEY_VOLUMEDOWN; power en PMIC (mt6359-keys). Matriz 8x9, single keys per group. | `mediatek,mt6853-keypad` (\&keypad en el dtsi, `KEYBOARD_MT6779`), `mt6359-keys` (`KEYBOARD_MTK_PMIC`) | **Adaptado** en el DTS de cannong (keypad,num-rows/cols + linux,keymap). |
| Carga / PMIC | MT6359 + MT6360 (`mt6360_pmu_chg`, `subpmic_pmu_eint` GPIO10), PD (`rt-pd-manager`) | `drivers/mfd/mt6360-core.c`, `drivers/power/supply/mt6360_charger.c`, `drivers/regulator/mt6360-regulator.c`, `drivers/usb/typec/tcpm/tcpci_mt6360.c`, `drivers/leds/flash/leds-mt6360.c`, `drivers/iio/adc/mt6360-adc.c`; en la config PECM30 | **Existe**, **adaptar** DTS. Bateria: faltan capacidad y tabla OCV. |
| Wi-Fi MT6631 | `MT6631` (`soc2_0`); modulos vendor `wlan_drv_gen4m.ko`, `wmt_drv.ko`, `wmt_chrdev_wifi.ko`, `connfem.ko` | `drivers/misc/mediatek/connectivity/wlan_drv_gen4m`, `wlan_consys`, `connfem` en el arbol mt6853-mainline; firmware en `lib/firmware/mediatek/mt6853/` | **Existe** (driver en arbol); **adaptar** DTS (memoria consys/wifi, reguladores) y probar con NVRAM de `nvdata` (`/APCFG/APRDEB/WIFI`). |
| Bluetooth | `bt_drv_connac1x.ko`; `btif@1100c000` | `drivers/bluetooth/btmtk.c`, `btmtkuart.c`, `btmtksdio.c`; nodo `\&btif` en dtsi | **Adaptar** y probar con firmware de vendor. |
| Audio | `mt6853-mt6359` (`/proc/asound/cards`), amplificadores `aw8622`/`aw87359`/`aw87519` en firmware vendor | codec `sound/soc/codecs/mt6359.c` existe; no hay DTS de placa MT6853 de audio en este arbol (solo mt8188/mt8192/mt8195) | **Portar** la parte de plataforma MT6853 + amplificadores; falta UCM (ver `nura-xiaomi-begonia` como patron). |
| GPU | `mali@13000000` (Mali-G57 MC2) | `drivers/gpu/drm/panfrost`, `CONFIG_DRM_PANFROST=y`, nodo `\&gpu` en el dtsi | **Existe**; **adaptar** OPP/relojes de MT6853T y reguladores. |
| Sensores | `bmi220_acc`, `bmi220_gyro`, `akm09918`, luz/proximidad MTK | `bmi220` no esta en mainline (`bma220` es otro chip); `akm09918` no esta (`ak8974`, `ak8975`, `stk3310`, `stk33502` si) | **Portar** bmi220 y akm09918; luz/prox MTK **falta**. |
| Modem | Modem MTK con `md1img`, `ap_md_*` y memoria reservada | Solo nodos de memoria reservada en el dtsi; sin driver de modem MT6853 en este arbol (`drivers/` no tiene ccci/rmnet) | **Falta**; trabajo aparte como `mt6853-mainline/modemmanager-mt6853` (fase tardia). |
| Camaras | 5 dispositivos en Camera Provider HAL v2.6; `cam1@1a030000`/`cam2@1a050000` etc. en el DT stock | dtsi con CAM_A/CAM_B/CAMSV e ISP; sensores de PECM30 (`ov16a10`, `imx355`, `gc02m1b`, `gc02k0`) no son los de cannong | **Portar** sensores de cannong; en el DTS de cannong `\&cam1` queda deshabilitado y sin `port` para no dejar phandles colgando. |
| Almacenamiento | UFS `11270000.ufshci` | `\&ufshci` + `\&ufsphy` en dtsi, `drivers/ufs/host/ufs-mediatek.c`, `phy-mtk-ufs.c`; habilitados en la config PECM30 | **Existe**, **adaptar** DTS (ya en cannong). |
| USB | `usb_xhci@11200000`, `usb0phy@11e40000`, `extcon_usb` | `\&usb`, `\&usb_host`, `\&u2phy`, `\&u2port0` en dtsi; TYPEC MT6360 | **Existe**, **adaptar** DTS; el initramfs ya lleva gadget ACM+ECM. |
| Consola / pstore | `console=tty0 console=ttyS0,921600n1`; ramoops `0x4d010000/0xe0000` | `\&apuart0`, watchdog MTK, `ramoops` en DTS, initramfs `init` | **Existe**; primer arranque marca `initramfs reached` / `pstore mounted`. |

## Lo que no esta en el volcado (no inventar)

- Capacidad y curva OCV de la bateria de cannong.
- Sensor exacto de luz/proximidad y camaras (marcas/modelos) de cannong.
- (Confirmado) PD IRQ en GPIO9, edge falling, segun dump stock (tcpc_pd).
- Si `fastboot boot` funciona en el LK de cannong (en PECM30 no; no usar sin probar).
