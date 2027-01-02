[English](README.md) | [Español](README.es.md) | [中文](README.zh.md) | [Русский](README.ru.md) | [العربية](README.ar.md)

# Cheip OS على هاتفي Xiaomi Redmi Note 9T (cannong)

أعمل على نقل Cheip OS إلى هاتفي Xiaomi Redmi Note 9T (`cannong`، MediaTek MT6853T).
هذا هو دفتر عملي العام: ما أجرّبه، وما يجيب عليه الهاتف، وما لا يزال ناقصًا.
نواة mainline أقلعت بالفعل على الهاتف حتى shell الخاص بـ initramfs. مشغّلا mainline
للوحة J22 والإضاءة الخلفية LM36273 يرتبطان، واللوحة تجيب على DCS، و`mediatek-drm`
ينشئ `fb0` (boot v13، 2026-12-31). في v18 (المُثبَّت، النواة `#9`) تتجاوز MT6853 كتلة DSC0 وتربط DITHER0 مباشرةً بـ DSI0 للوحات التي لا تستخدم DSC: `FRAME_DONE` يعود للظهور، ولا يوجد `commit wait timed out`، ويرى القبطان الطرفية/وحدة التحكم بخلفية بيضاء على الشاشة الفيزيائية. في v29 (2027-01-02) يرفع مشغّل اللمس FocalTech FT8720M (الرقعة `0007`) البرنامج الثابت الحقيقي `focaltech_ft8720m.fw` (خارج المستودع) إلى ذاكرة الشريحة، فيجتاز فحصَي ECC ويشغّل التطبيق (chip id 0x87)؛ واللمس على لوحة مفاتيح الطرفية على الشاشة يستجيب على الشاشة الفيزيائية؛ ويحافظ v30 على السلوك نفسه (واللمس مؤكَّد على الشاشة الفيزيائية أيضًا) وينقل تشخيصات المشغّل إلى `dev_dbg`. كما يُقلع rootfs الخاص بـ Cheip OS (H4) على الهاتف من `userdata` الداخلي (`cheip-shell` 0.6.46، `postmarketos-ui-cheip`، `cheip-device-xiaomi-cannong` 0.1.0) ولا يقلع إلا حتى شاشة الترحيب (`graphical.target` مع `cheip-shell.service` نشط) ويستجيب عبر SSH على `172.16.42.1`. في v32 (2027-01-02) يحمّل مشغّل اللمس البرنامج الثابت داخل Cheip OS (`firmware started, chip id 87`)، واللمس يستجيب في واجهة Cheip OS (مؤكَّد على الشاشة الفيزيائية)؛ وبقية المشغّلات لا تعمل بعد في Cheip OS. وGPU وWi-Fi والصوت والمستشعرات والشحن والمودم وبيانات USB ما زالت قيد الانتظار.
- Cheip OS: https://github.com/cheipstudio-cmyk/cheip-os
- نسختي (fork): https://github.com/vicentolabs/cheip-os
- طلب الدمج المفتوح (cannong، مسودة): https://github.com/cheipstudio-cmyk/cheip-os/pull/634
- منفذ شقيق (realme Pad RMP2103، بنفس طريقة العمل): https://github.com/vicentolabs/realme-rmp2103-port
- مجلد طلب الدمج (pull request): `devices/xiaomi-cannong/`
- المشرف: vicentolabs

كلما نشرت تقدمًا في طلب الدمج، أحدّث أيضًا
`devices/xiaomi-cannong/` في هذا المستودع.

## الهاتف

| | |
|---|---|
| الطراز | Xiaomi Redmi Note 9T (`M2007J22G`) |
| الاسم الرمزي | `cannong` (أما Redmi Note 9 5G فهو `cannon`) |
| المعالج | MediaTek MT6853T (عائلة Dimensity 700/720)؛ شجرة الجهاز الأصلية: `mediatek,MT6853` |
| المعالج / الرسوميات | 2x Cortex-A76 + 6x Cortex-A55 / Mali-G57 MC2 (Panfrost في mainline) |
| الذاكرة / التخزين | 4 GB / 64-128 GB UFS (UFSHCI `11270000.ufshci`) |
| الشاشة | 6.53 بوصة 1080 x 2340، 60 Hz؛ `LCM_name=dsi_vdo_j22_43_03_0c_lcm_drv` (لوحة "J22") |
| اللمس | FocalTech `fts` على SPI4 (`11018000.spi4`)، `/dev/input/event2`؛ الأزرار `mtk-kpd` (`event1`) |
| PMIC / الشحن | MT6359 + شريحة فرعية MT6360 (`mt6360_pmu_chg`)، مقياس بطارية MT6359 |
| Wi-Fi / Bluetooth | MediaTek MT6631 (Wi-Fi، `soc2_0`) + connac1x (Bluetooth) |
| الكاميرات / المستشعرات | 5 كاميرات في HAL؛ bmi220 (تسارع/جيروسكوب)، akm09918 (مغناطيسي)، مستشعر الإضاءة/القرب من MTK |
| Android الأصلي | MIUI 14 Global `V14.0.4.0.SJEMIXM`، Android 12، النواة 4.14.186 |
| محمل الإقلاع | LK مفتوح (`unlocked: yes`، verified boot orange)، وMagisk 31.1 على `boot` |

توجد النسخ الاحتياطية وملفات الشركة المصنعة **خارج المستودع**، في
`D:\Documentos\CheipOS\Xiaomi Redmi Note 9T\cannong-dump\`. الملخص مع الأدلة في
[docs/HARDWARE-cannong.md](docs/HARDWARE-cannong.md).

## الحالة (2027-01-02)

| المرحلة | الحالة |
|---|---|
| خط الأساس: ROM الرسمية، Magisk/root، ADB، التقاط السجلات، نسخة النظام الأصلي | **تم واختُبر** في 2026-12-30 |
| بناء mainline | النواة `7.3.0` (`mt6853-mainline/linux` الإيداع `43bc14ae`)، الإعدادات، DTS، initramfs وصور `boot` مبنية على الحاسوب |
| اختبارات قسم `boot` | بُنيت 32 صورة وجُرّبت على الهاتف (v1 إلى v32)؛ بعد كل محاولة فاشلة استعدت نسخة `boot` الأصلية |
| v7 (آخر محاولة توقفت في LK) | AVB وoverlay الخاص بـ dtbo وفحوص `/scp` والذاكرة تمر، و`mblock_sanity_check:PASS`؛ LK يعلق في `reserved_memory_conflict_check` |
| إقلاع mainline (v8) | **نواة mainline تُقلع** `7.3.0-g8011896ca913-dirty` حتى shell `pecm30 # ` في initramfs؛ وحدة التحكم عبر USB serial gadget (CDC ACM، COM13)، و`ramoops`/pstore مُسجَّل عبر bootargs |
| الشاشة (v18) | يرتبط مشغّلا لوحة J22 والإضاءة الخلفية LM36273: `J22 prepare` و`J22 init sequence done, err=0` وDCS power mode `0x9c`؛ وينشئ `mediatek-drm` الـ `fb0` (`mediatekdrmfb`، 1080x2340، stride 4352)، و`card1-DSI-1` في حالة `connected`/`enabled`. في v14 طابق توقيت VDO غير DSC في MT6853 نسخة GPL؛ وقرأ v15 وv16 سجلات LM36273 عبر I2C واختبرا `0x0c=0x26`؛ وv17 (النواة `#8`) استخدم وضع relay لـ DSC0 فبقي الرمادي مع `commit wait timed out`. وv18 (مُثبَّت، النواة `#9`) يتجاوز DSC0 ويربط DITHER0 مباشرةً بـ DSI0 (تجاوز SPR0): MMSYS `f10=1 f20=1 f2c=0 f30=1`، و`DSC_CON=0x10` (BYPASS فقط)، و`DSI_INTSTA=0x80000790` بدون `BUFFER_UNDERRUN` أو `INP_UNFINISH`، ويعود `FRAME_DONE` للظهور بعد مسحه، ولا يوجد `commit wait timed out`. مع تعبئة `fb0` بالأبيض والسطوع 2047 يرى القبطان **الطرفية/وحدة التحكم بخلفية بيضاء** على الشاشة الفيزيائية |
| اللمس (v29/v30) | مشغّل FocalTech FT8720M عبر SPI (الرقعة `0007`) يرتبط وينشئ `fts_ts` في `/dev/input/event3`. لا فلاش في الشريحة وهي تُقلع في وضع ROM: يرفع المشغّل `focaltech_ft8720m.fw` (180.224 B، نسخة من `focaltech_ts_fw_xinli3th.bin`، خارج المستودع) إلى PRAM/DRAM في كل إقلاع. v29: `fw loaded: 180224 bytes`، pram 63996، dram 4904، `ecc ok at 000000 len 63996: e656`، `ecc ok at 000000 len 4904: e785`، `firmware started, chip id 87`، `fw task done`؛ واللمس على لوحة المفاتيح على الشاشة يستجيب على الشاشة الفيزيائية. يحافظ v30 على السلوك نفسه واللمس مؤكَّد على الشاشة الفيزيائية أيضًا: التشخيصات فقط انتقلت إلى `dev_dbg`، والـ probe لم يعد يقرأ الشريحة ولا البرنامج الثابت، وصُحّح نص Kconfig. الالتقاطات في `capturas/v29-serial/` و`capturas/v29-touch/` و`capturas/v30-serial/` |
| Cheip OS (H4) | **يقلع حتى شاشة الترحيب؛ وفي v32 اللمس يعمل داخل Cheip OS** (2027-01-02، لا توجد صورة بعد): `cheip-shell-0.6.46-r0` و`postmarketos-ui-cheip-0.6.46-r0` و`cheip-device-xiaomi-cannong-0.1.0-r0` مثبّتة على `userdata` الداخلي؛ يُقلع حتى `graphical.target` مع `cheip-shell.service` نشط، وSSH على `user@172.16.42.1`. v32 (`boot-cheip-v32.img`، نواة v30): `FocalTech FT8720M touchscreen ready`، `firmware started, chip id 87` عند 16.1 ث، `fts_ts` في `/dev/input/event3`، IRQ 28 `fts_ts`؛ يؤكّد القبطان أن اللمس يستجيب في Cheip OS على الشاشة الفيزيائية. وبقية المشغّلات لا تعمل بعد في Cheip OS. الالتقاطات في `capturas/h4-rootfs/` و`capturas/h4-serial/` و`capturas/v31-cheip-serial/` و`capturas/v32-cheip-serial/` |
| GPU، Wi-Fi، Bluetooth، الصوت، المستشعرات، الشحن، المودم، بيانات USB... | قيد الانتظار |
السجل الذي يحتوي صفًا لكل محاولة هو [experimentos.md](experimentos.md). باختصار:

- v1 وv2: أولى الصور، بـ FDT خام في حقل `dtb` وبدون AVB footer؛ لم يعد ADB، وما التُقط من pstore كان من Android الأصلي فقط.
- v3: جدول DT؛ LK يقرأ الجدول لكن AVB يرفض الصورة (بدون AVB footer، `avb_ret = 6`).
- v4: أُضيف AVB footer وvbmeta الأصلي؛ AVB يمر، لكن LK لا يستطيع إنشاء `/firmware` لأن FDT لا يحتوي على فراغ حر.
- v5: أُضيف الفراغ ونُقلت strings؛ يفشل overlay الخاص بـ dtbo لأن DTB لا يحتوي على `/__symbols__`.
- v6: أُنشئت 62 عقدة stub و`__symbols__`؛ يمر overlay ويتوقف LK عند `mt_boot.c:1120` لعدم وجود عقدة `mediatek,scp`.
- v7: أُضيف stub لـ `scp` بحالة معطلة وعقدة `zone-movable-cma-memory`؛ تمر هذه الفحوص و`mblock_sanity_check:PASS`، ثم يعلق LK في حلقة لا نهائية عند `reserved_memory_conflict_check:1707 failed i:6 0:1:1:1`.
- v8: أُزيلت من DTS كل عقد `/reserved-memory` التي يضيفها LK بنفسه (يضيفها كـ `mblock-<n>-<name>` بعد فحصه) وتمرير `ramoops.*` عبر bootargs. يُظهر الهاتف نفسه كـ USB CDC ACM + ECM gadget، ويستجيب shell الخاص بـ initramfs على COM13، ويُظهر سجل النواة 32 عقدة `mblock-*` من LK، وتسجيل `ramoops`/pstore، وعمل UFS. ما زال Wi-Fi ينقصه firmware (`mediatek/mt6853/soc2_0_ram_mcu_3c_1_hdr.bin`).
- v9: تغيير واحد في `drivers/gpu/drm/sysfb/simpledrm.c`: إذا كان framebuffer داخل `System RAM` (يحجزه LK بـ `map non-reusable` بدون `no-map`، فهو ضمن الخريطة الخطية)، يُستخدم `devm_memremap(..., MEMREMAP_WB)` + `iosys_map_set_vaddr` بدل `devm_ioremap_wc` الذي يرفضه arm64 على RAM. يرتبط `simpledrm` وتظهر `fb0`/`fbcon` (1080x2340، 135x146) و`/dev/dri/card0`؛ الشاشة الفعلية بانتظار التأكيد لأن النواة عند 31.7 ثانية تعطّل `panel-bias-positive`/`panel-bias-negative` (منظّمان بلا مستخدم لعدم وجود مشغّل لوحة J22).
- v10: تغيير واحد في DTS: `regulator-always-on` على `panel_pos` (GPIO137، VSP) و`panel_neg` (GPIO138، VSN). يبقى منظّما الانحياز في `state=enabled` بعد 31.7 ثانية (حيث كان v9 يعطّلهما) وحتى 4 دقائق من uptime على الأقل؛ و`simpledrm` و`fb0` و`fbcon` تعمل كما في v9 بدون أخطاء. الشاشة الفعلية ما زالت سوداء تمامًا و`/sys/class/backlight` فارغ: قطع الانحياز لم يكن السبب الوحيد، لأن mainline لا يملك مشغّل لوحة J22 (`j22_43_03_0c,vdo`؛ `mediatek-drm` يطبع component match فقط ولا يربط `dsi@14013000` أبدًا) ولا مشغّل إضاءة خلفية FT8720M.
- v11: أول نقل لمشغّلي لوحة J22 والإضاءة الخلفية LM36273. يرتبط `lm36273-backlight 7-0011` (`LM36273 bias up, backlight at 2047/2047`)، ويربط `mediatek-drm` الـ DSI وينشئ `fb0: mediatekdrmfb` 1080x2340؛ و`card1-DSI-1` في حالة `connected`/`enabled`. لم يكن لهذه النسخة من المشغّل سجلات خاصة؛ النتيجة الفعلية غير مسجلة.
- v12: مشغّل J22 يطبع `J22 prepare` و`J22 init sequence done, err=0` وDCS power mode `0x9c`؛ و`DSI_TXRX_CTRL=0x0001007C` (DIS_EOT مفعّل). الـ `fb0`/DRM نشطان (`plane[37]` مع fbcon fb 1080x2340 pitch 4352، وCRTC `active=1`)، لكن عدّاد IRQ الخاص بـ DSI يبقى 9 خلال ثانيتين؛ تعبئة fb وتغيير السطوع مقبولان. النتيجة الفعلية غير مسجلة.
- v13: التغيير الوحيد في النواة مقابل v12: `DSI_TXRX_CTRL=0x0001003C` (إزالة DIS_EOT، وتفعيل EOT كما في `MIPI_DSI_MODE_EOT_PACKET` في GPL). نفس الإقلاع، اللوحة تجيب، و`fb0` وDRM نشطان؛ تعبئة `/dev/fb0` بالأبيض وسطوع 2047 مقبولان، وDRM `enabled connected`. يرى القبطان رماديًا موحّدًا بلا صورة ودون تغيّر في السطوع.
- v14: مُثبَّت عبر fastboot (`product: cannong`)؛ النواة `#7 SMP PREEMPT Thu Dec 31 17:30:25 CET 2026`. رقعة جديدة `0005-drm-mediatek-mtk-dsi-mt6853-use-vendor-vdo-timing.patch`: في MT6853 بدون DSC تُحاذى بايتات HSA/HBP/HFP إلى 4 بايت دون طرح دورات D-PHY ولا يُعاد كتابة `DSI_HSTX_CKL_WC`، كما في GPL MT6853. يؤكد الالتقاط `HSA_WC=0x2C`، `HBP_WC=0x38`، `HFP_WC=0x14C`، `HSTX_CKL_WC=0x00010000`؛ تُقبل تعبئة `fb0` بالأبيض والسطوع 0/2047، وDRM `enabled connected`، والانحياز `enabled`. القبطان لا يزال يرى **رماديًا موحّدًا بلا صورة**. الالتقاط في `capturas/v14-serial/`، والتفاصيل في `experimentos.md`.
- v15: إعادة تثبيت v14 (النواة `#7`) مع أدوات I2C في initramfs. مع `fb0` بالأبيض يرى القبطان رماديًا موحّدًا عند السطوع 2047 و0 و2047 مرة أخرى. يقرأ `i2cget` شريحة LM36273 على i2c7@0x11: `REV=0x05`، `BC1=0x60`، `BC2=0xcd`، `BL_ENABLE=0x17`، `BIAS_CONF1=0x9e`، `BIAS_CONF2=0x11`، `VPOS/VNEG=0x1e`، `OPTION1=0x26`، `OPTION2=0x75`؛ عند السطوع 2047 يعطي `BB_LSB/MSB=0x01/0xf3`، وعند السطوع 0 يعطي `0x00/0x00` و`BC2=0xcd`. في ذلك الالتقاط بقي `fb0_blank=4`. الالتقاط في `capturas/v15-lm36273/`، والتفاصيل في `experimentos.md`.
- v16: اختبار `0x0c=0x26` (`i2cset -f -y 7 0x11 0x0c 0x26 b`) على v14 عند السطوع 2047 و0، مع `fb0` بالأبيض و`blank=0`. يُقرأ السجل مرة أخرى `0x26` وتبقى الشاشة رمادية موحّدة عند 2047 و0 و2047 مرة أخرى. سجلات Android المقروءة في الجلسة نفسها تعطي قيم LM36273 نفسها إلا `0x0c=0x26` و`BB_LSB/MSB=0x07/0xf0` عند 2047. الالتقاط في `capturas/v16-mainline-0c26/`، والمقارنة مع Android في `experimentos.md`.
- v17: رقعة جديدة `0006-drm-mediatek-mtk-dsc-use-relay-mode-when-mt6853-panel-has-no-dsc.patch`: في `mt6853_dsc` بدون `dsc` (لوحة J22) يكتب `mtk_dsc_config()` فقط `DSC_RELAY` (البت 5) ولا يكتب `mtk_dsc_start()` قيمة `DSC_EN`؛ ومسار PECM30 مع DSC لا يتغير. مُثبَّت عبر fastboot (النواة `#8`): `DSC_CON=0x00000030`، `DSC_SHADOW=0x40`، `DSI_INTSTA=0x80005790` (busy و`BUFFER_UNDERRUN` و`INP_UNFINISH`)، ويظهر الآن في `dmesg` `commit wait timed out` على DSI-1 و`sync_state() pending due to 14012000.dsc`. تُقبل تعبئة `fb0` بالأبيض والسطوع 2047، لكن القبطان لا يزال يرى **رماديًا موحّدًا بلا صورة**. الالتقاط في `capturas/v17-dsc-relay/`، والتفاصيل في `experimentos.md`.
- v18: رقعة جديدة `0006-drm-mediatek-mt6853-route-non-dsc-panels-directly-dither-to-dsi.patch` تحل محل رقعة relay في v17 (أُلغي تغيير `mtk_ddp_comp.c`). للوحة بلا DSC على MT6853، تتجاوز `mtk_crtc_bypass_dsc()` في `mtk_crtc.c` الكتلة DSC0 في `hw_init`/`hw_fini` وتربط DITHER0 مباشرةً بـ DSI0، مع مسارات مباشرة في `mt6853-mmsys.h` (DITHER0 -> تجاوز SPR0 -> DSI0: `0xf20=BIT(0)`، `0xf2c=0`، `0xf10=BIT(0)`، `0xf30=1`)؛ وPECM30 مع DSC وMT8195 لا يتغيران. مُثبَّت عبر fastboot (النواة `#9`): `DSC_CON=0x10`، `DSI_INTSTA=0x80000790`، و`FRAME_DONE` يعود للظهور بعد مسحه، ولا يوجد `commit wait timed out`؛ مع تعبئة `fb0` بالأبيض والسطوع 2047 يرى القبطان **الطرفية/وحدة التحكم بخلفية بيضاء** على الشاشة الفيزيائية. الالتقاط في `capturas/v18-serial/`، والتفاصيل في `experimentos.md`.
- v19: رقعة جديدة `0007-input-focaltech-add-ft8720m-spi-driver.patch` (مشغّل FocalTech FT8720M/FT8719 عبر SPI، يقرأ `focaltech_ft8720m.fw`، pram 63996 B وdram 4904 B)؛ `build.sh` يطبّق `0001` إلى `0007` ويضيف DTS توقيتات CS و`vdd-supply = <&mt6360_ldo2>` وLDO2 `VTP` 2.8 V always-on. مُثبَّت عبر fastboot (النواة `#10`): المشغّل يرتبط وينشئ `fts_ts` في `/dev/input/event3`، ويردّ ROM bootloader (`0x87 0x20`)، لكن بدون برنامج ثابت يكون chip id هو `0xef` ولا توجد أحداث. الالتقاط في `capturas/v19-tactil/`، والتفاصيل في `experimentos.md`.
- v20: نفس النواة `#10` و`Image-v19.gz`؛ initramfs v20 مع `lib/firmware/focaltech_ft8720m.fw` (180.224 B، نسخة من `focaltech_ts_fw_xinli3th.bin`، خارج المستودع). مُثبَّت عبر fastboot: يُحمَّل البرنامج الثابت (`fw loaded: 180224 bytes`، pram 63996، dram 4904، ECC OK، `firmware started, chip id 87`، `fw task done`) وعند اللمس والتمرير تصل الأحداث عبر `/dev/input/event3`. الالتقاط في `capturas/v20-tactil/`، والتفاصيل في `reportes/2027-01-02-tactil.md`.
- v21: نسخة من مشغّل اللمس مع تتبّع حالة SPI: الكتابة إلى `0x55` تُعيد الحالة `03` وكل القراءات تُعيد `0b`، وboot id `00 00`، لذلك يفشل probe (`-ENODEV: FocalTech FT8720M not found`) ويبقى `spi4.0` بلا مشغّل. الالتقاط في `capturas/v21-serial/`.
- v22: تتبّع إضافي للنقل (السرعة، tx، rx)؛ القراءات الفارغة نفسها و`-ENODEV` نفسه. الالتقاط في `capturas/v22-serial/`.
- v23: يتعرّف المشغّل على الشريحة عبر ROM bootloader (`boot id 87 20`)، لكن سجلات التطبيق لا تزال `0xef` فينتظر probe حتى `-ETIMEDOUT: touch firmware did not start` (probe -110). الالتقاط في `capturas/v23-serial/`.
- v24: لم يعد probe يشترط إقلاع البرنامج الثابت: يرتبط المشغّل وينشئ `fts_ts` في `/dev/input/event3` مع `firmware 0xef`، دون أحداث. الالتقاط في `capturas/v24-serial/`.
- v25: أضاف المشغّل رفع البرنامج الثابت إلى RAM عبر ROM bootloader (PRAM/DRAM مع ECC) بقراءة `focaltech_ft8720m.fw`، والإعداد يحمل `CONFIG_EXTRA_FIRMWARE="focaltech_ft8720m.fw"` مع ملف تجريبي؛ الالتقاط يُظهر فقط shell التصحيح في postmarketOS مع pstore فارغ. الالتقاط في `capturas/v25-pstore/`.
- v26 / v26b: مهمة البرنامج الثابت عند 15 ث لا تجد الملف (`Direct firmware load for focaltech_ft8720m.fw failed with error -2`). الالتقاط في `capturas/v26b-serial/`.
- v27: ملف تجريبي للبرنامج الثابت (131.072 B) أُضيف إلى initramfs: يُرفع (`fw loaded: 131072 bytes`، pram 123464، dram 16022) لكن ECC لا يتطابق (`host ffa9 tp 16ea`) ويفشل الرفع بـ -5. الالتقاط في `capturas/v27-serial/`.
- v28: فحوص ECC على كتل أصغر من الملف التجريبي تعطي `DIFF` في معظمها؛ يفشل الرفع بـ -5. الالتقاط في `capturas/v28-serial/`.
- v29: البرنامج الثابت الحقيقي `focaltech_ft8720m.fw` (180.224 B، نسخة من `focaltech_ts_fw_xinli3th.bin`، خارج المستودع): `fw loaded: 180224 bytes`، pram 63996، dram 4904، ECC OK (`e656`، `e785`)، `firmware started, chip id 87`، `fw task done`؛ واللمس على لوحة المفاتيح على الشاشة يستجيب على الشاشة الفيزيائية. الالتقاطات في `capturas/v29-serial/` و`capturas/v29-touch/`.
- v30: السلوك نفسه كـ v29 (واللمس مؤكَّد على الشاشة الفيزيائية)؛ فقط تشخيصات المشغّل انتقلت إلى `dev_dbg`، وprobe لم يعد يقرأ الشريحة ولا البرنامج الثابت، وصُحّح نص Kconfig. مُثبَّت عبر fastboot (النواة `#11`): `FocalTech FT8720M touchscreen ready`، `firmware started, chip id 87` عند 16.1 ث، `fts_ts` في `/dev/input/event3` وIRQ 28 `fts_ts`. الالتقاط في `capturas/v30-serial/`.
- v31: إقلاع Cheip OS بنواة v30 (`boot-cheip-v31.img`، sha256 `2b566b713d2b1893a8a732dde372b685f08e3f000035800dbfb27c8b2034856e`): يصل systemd إلى `graphical.target` مع `cheip-shell.service` نشط، لكن مشغّل اللمس يطلب `focaltech_ft8720m.fw` عند 15.8 ث قبل تركيب rootfs. يضبط initramfs الخاص بـ pmOS المسار `firmware_class.path=/lib/firmware/postmarketos` عند البدء، وانتظار `pmos.debug-shell` يؤخّر تركيب rootfs، لذلك يفشل الطلب بـ `-2`. الالتقاط في `capturas/v31-cheip-serial/`.
- v32: النواة وDTB نفسها كـ v31؛ التغيير الوحيد هو initramfs الذي يحتوي `focaltech_ft8720m.fw` في `/lib/firmware/postmarketos/` (وموجود أيضًا في rootfs في `/usr/lib/firmware/postmarketos/`). `boot-cheip-v32.img` sha256 `7d282fa999db47f02a299c842edd74fe7839e7684f88a8d3022f1e42288c3b2d`. داخل Cheip OS: `FocalTech FT8720M touchscreen ready`، `firmware started, chip id 87` عند 16.1 ث، `fts_ts` في `/dev/input/event3`، IRQ 28 `fts_ts` (العدّاد من 3 إلى 18 بعد اللمس)؛ يؤكّد القبطان أن اللمس يعمل في Cheip OS على الشاشة الفيزيائية. الالتقاط في `capturas/v32-cheip-serial/`.

لا تُنشر هنا أي صورة `boot`. اللقطات والصور والنسخ الاحتياطية محلية ويتجاهلها git.

## من أين تبدأ

- [docs/INVESTIGACION.md](docs/INVESTIGACION.md): المصادر المجمعة وما يقدمه كل منها.
- [docs/PLAN.md](docs/PLAN.md): مراحل النقل والمعيار القابل للقياس في كل محاولة.
- [docs/BUCLE.md](docs/BUCLE.md): الحلقة Android+Magisk -> build -> fastboot -> logs.
- [docs/HARDWARE-cannong.md](docs/HARDWARE-cannong.md): بطاقة العتاد مع الأدلة.
- [docs/DRIVERS-cannong.md](docs/DRIVERS-cannong.md): مصفوفة المشغلات (الأصلي 4.14 مقابل mt6853-mainline).
- [experimentos.md](experimentos.md): المحاولات v1 إلى v32، وسبب الفشل وأدلة كل منها.
- [devices/xiaomi-cannong/](devices/xiaomi-cannong/): المجلد المخصص لطلب الدمج في cheip-os.
- [reportes/](reportes/): سجلات الجلسات (ابدأ بـ [2026-12-30-kernel.md](reportes/2026-12-30-kernel.md)).
- [docs/PROMPT-DOCUMENTACION.md](docs/PROMPT-DOCUMENTACION.md): قالب التوثيق الخاص بـ cannong، بما فيه ما يجب ألا يظهر في هذا المستودع العام.

## النواة

نواة mainline من https://github.com/mt6853-mainline/linux، مثبتة على الإيداع
`43bc14ae190f2fc181113e4f1fd594b937bb24f9` (الفرع `pecm30-v7.3`). قيمة sha512
لأرشيف هذا الإيداع:
`52fd3688577634c16d9f58a698852a0e91f737ee7649519f4a15e3fd642a93cd1377ba5d17aa1a34889ee775a6655c89e56684949e213dafbaa2127670bb90ce`.
يتحقق منها `devices/xiaomi-cannong/build.sh` قبل البناء؛ التفاصيل في
[devices/xiaomi-cannong/kernel/README.md](devices/xiaomi-cannong/kernel/README.md).

## الأدوات

- للقراءة فقط، مجربة على الهاتف: `bash tools/estado.sh`، `bash tools/leer-pstore.sh`، `bash tools/capturar-logs.sh`.
- `bash tools/construir-boot.sh <salida.img>`: يبني صورة boot على الحاسوب (جدول DT، عقد stub لـ dtbo، AVB footer من `boot.img` الأصلي). استُخدم من v1 إلى v32.
- `tools/captura-v14-serial.sh` و`tools/captura-lm36273-i2c.sh`: سكربتات shell تُلصق عبر COM13 لالتقاطات v14 إلى v17 (تعبئة fb0 بالأبيض، السطوع، وسجلات DSI وLM36273).
- `bash tools/probar-boot.sh <imagen.img> --si`: مسودة، لم يُنفذ (يكتب في `boot`: فقط القبطان وبعد الموافقة).
- `bash devices/xiaomi-cannong/build.sh`: يعيد بناء النواة المثبتة وinitramfs و`boot-mainline.img` على الحاسوب.

## بنية المستودع

| المسار | المحتوى |
|---|---|
| `README*.md` | هذا الملف بالإنجليزية والإسبانية والصينية والروسية والعربية |
| `devices/xiaomi-cannong/` | المجلد المخصص لطلب الدمج في cheip-os |
| `devices/xiaomi-cannong/kernel/` | DTS والإعدادات والرقعات `0001-...` إلى `0007-...` وملاحظات النواة |
| `devices/xiaomi-cannong/build.sh` | بناء قابل للتكرار على الحاسوب |
| `docs/` | البحث، الخطة، الحلقة، العتاد والمشغلات |
| `reportes/` | سجلات الجلسات |
| `tools/` | سكربتات القراءة وباني صورة boot |

## الترخيص

GPL-3.0-or-later، مثل Cheip OS. انظر [LICENSE](LICENSE).
