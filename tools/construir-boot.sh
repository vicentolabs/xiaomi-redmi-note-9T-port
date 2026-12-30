#!/usr/bin/env bash
# BORRADOR (no ejecutado aun con un build real de cannong).
# Empaqueta un boot.img Android v2 a partir del kernel mainline.
# Uso:
#   KERNEL_OUT=<dir O= del build> DTB=<ruta mt6853-cannong.dtb> INITRAMFS=<cpio.gz> \
#     bash tools/construir-boot.sh artefactos/boot-mainline.img
# Las direcciones de carga por defecto son las de PECM30 (mt6853-mainline). ANTES de
# usar en cannong hay que leer las de la boot stock de cannong con unpack_bootimg y,
# si difieren, pasarlas por entorno (BASE_ADDR, KERNEL_OFFSET, RAMDISK_OFFSET,
# TAGS_OFFSET, DTB_OFFSET). Ver docs/BUCLE.md.
set -eu
OUT="${1:-}"
if [ -z "$OUT" ]; then
  echo "uso: KERNEL_OUT=... DTB=... INITRAMFS=... bash tools/construir-boot.sh <salida.img>"
  exit 2
fi
: "${KERNEL_OUT:?falta KERNEL_OUT (directorio O= del build del kernel)}"
: "${DTB:?falta DTB (mt6853-cannong.dtb)}"
: "${INITRAMFS:?falta INITRAMFS (initramfs .cpio.gz)}"
KERNEL_IMG="${KERNEL_IMG:-$KERNEL_OUT/arch/arm64/boot/Image.gz}"
[ -f "$KERNEL_IMG" ] || { echo "ERROR: no existe $KERNEL_IMG"; exit 1; }
[ -f "$DTB" ] || { echo "ERROR: no existe $DTB"; exit 1; }
[ -f "$INITRAMFS" ] || { echo "ERROR: no existe $INITRAMFS"; exit 1; }
command -v mkbootimg >/dev/null 2>&1 || { echo "ERROR: falta mkbootimg (android-sdk boot image tools o pip install mkbootimg)"; exit 1; }

BASE_ADDR="${BASE_ADDR:-0x40000000}"
KERNEL_OFFSET="${KERNEL_OFFSET:-0x00080000}"
RAMDISK_OFFSET="${RAMDISK_OFFSET:-0x07c80000}"
TAGS_OFFSET="${TAGS_OFFSET:-0x0bc80000}"
DTB_OFFSET="${DTB_OFFSET:-0x0bc80000}"
PAGESIZE="${PAGESIZE:-2048}"
CMDLINE="${CMDLINE:-console=ttyS0,921600n1 console=tty0 rdinit=/init ignore_loglevel clk_ignore_unused ramoops.mem_address=0x4d010000 ramoops.mem_size=0xe0000 ramoops.console_size=0x40000 ramoops.pmsg_size=0x10000}"

mkdir -p "$(dirname "$OUT")"
mkbootimg --header_version 2 --pagesize "$PAGESIZE" \
  --base "$BASE_ADDR" --kernel_offset "$KERNEL_OFFSET" \
  --ramdisk_offset "$RAMDISK_OFFSET" --tags_offset "$TAGS_OFFSET" \
  --dtb "$DTB" --dtb_offset "$DTB_OFFSET" \
  --kernel "$KERNEL_IMG" --ramdisk "$INITRAMFS" --cmdline "$CMDLINE" \
  --output "$OUT"
echo "generado: $OUT ($(wc -c < "$OUT" | tr -d ' ') bytes)"
if command -v unpack_bootimg >/dev/null 2>&1; then
  echo "--- cabecera (unpack_bootimg) ---"
  unpack_bootimg --boot_img "$OUT" 2>&1 | head -25 || true
fi
echo "Comprueba que las direcciones coinciden con la boot stock de cannong."
