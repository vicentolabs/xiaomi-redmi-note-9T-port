#!/usr/bin/env bash
# BORRADOR: no ejecutado aun con un build real de cannong (faltan kernel, DTB e initramfs).
# Empaqueta un boot.img Android v2 para cannong. Receta alineada con
# mt6853-mainline/pecm30-linux-rootfs/scripts/build-pecm30-boot.sh.
#
# Cabecera de la boot stock de cannong (leida del header de la imagen oficial
# MIUI 14 V14.0.4.0.SJEMIXM, images/boot.img; sha256 2139d8bd497f1a29efe39b83869c017709386b834604e5eead4e59f247a7e11e):
#   header_version 2, header_size 1660, pagesize 2048
#   kernel_addr  0x40080000 (base 0x40000000 + 0x00080000)
#   ramdisk_addr 0x47c80000 (base + 0x07c80000)
#   tags_addr    0x4bc80000 (base + 0x0bc80000)
#   dtb_addr     0x4bc80000 (base + 0x0bc80000)
#   second_size 0
# Coincide con PECM30. Como en PECM30, para el kernel mainline se usa el
# text_offset del header ARM64 Image (moderno: 0) como kernel_offset.
#
# Lo que hace:
#  1. Copia el DTB y le mete /chosen linux,initrd-start/end (0x47c80000 .. fin).
#  2. Lo rellena con 128 KB libres (dtc -p 0x20000), como la receta de PECM30.
#  3. Empaqueta con mkbootimg (header v2, pagesize 2048).
#  4. Muestra la cabecera con unpack_bootimg si esta disponible.
#
# Uso:
#   KERNEL_OUT=<dir O= del build> DTB=<ruta mt6853-cannong.dtb> INITRAMFS=<cpio.gz> \
#     bash tools/construir-boot.sh artefactos/boot-mainline.img
# Variables opcionales: KERNEL_IMG (por defecto $KERNEL_OUT/arch/arm64/boot/Image,
#   o Image.gz si no existe Image), CMDLINE, BASE_ADDR, KERNEL_OFFSET,
#   RAMDISK_OFFSET, TAGS_OFFSET, DTB_OFFSET, PAGESIZE, DTB_PAD (0x20000).
set -eu
OUT="${1:-}"
if [ -z "$OUT" ]; then
  echo "uso: KERNEL_OUT=... DTB=... INITRAMFS=... bash tools/construir-boot.sh <salida.img>"
  exit 2
fi
: "${KERNEL_OUT:?falta KERNEL_OUT (directorio O= del build del kernel)}"
: "${DTB:?falta DTB (mt6853-cannong.dtb)}"
: "${INITRAMFS:?falta INITRAMFS (initramfs .cpio.gz)}"
if [ -z "${KERNEL_IMG:-}" ]; then
  if [ -f "$KERNEL_OUT/arch/arm64/boot/Image" ]; then
    KERNEL_IMG="$KERNEL_OUT/arch/arm64/boot/Image"
  else
    KERNEL_IMG="$KERNEL_OUT/arch/arm64/boot/Image.gz"
  fi
fi
for f in "$KERNEL_IMG" "$DTB" "$INITRAMFS"; do
  [ -f "$f" ] || { echo "ERROR: no existe $f"; exit 1; }
done
for t in mkbootimg fdtput dtc; do
  command -v "$t" >/dev/null 2>&1 || { echo "ERROR: falta $t (mkbootimg de android-sdk o pip, y device-tree-compiler)"; exit 1; }
done

BASE_ADDR="${BASE_ADDR:-0x40000000}"
RAMDISK_OFFSET="${RAMDISK_OFFSET:-0x07c80000}"
TAGS_OFFSET="${TAGS_OFFSET:-0x0bc80000}"
DTB_OFFSET="${DTB_OFFSET:-0x0bc80000}"
PAGESIZE="${PAGESIZE:-2048}"
DTB_PAD="${DTB_PAD:-0x20000}"
CMDLINE="${CMDLINE:-earlycon console=ttyS0,921600n1 console=tty0 rdinit=/init ignore_loglevel log_buf_len=8M clk_ignore_unused bootopt=64S3,32N2,64N2}"

# kernel_offset: text_offset del header ARM64 Image (offset 8, u64 LE).
if [ -z "${KERNEL_OFFSET:-}" ]; then
  KERNEL_OFFSET="$(python3 - "$KERNEL_IMG" <<'PY'
import struct, sys
with open(sys.argv[1], 'rb') as fh:
    head = fh.read(64)
if len(head) == 64 and head[56:60] == b'ARM\x64':
    print(hex(struct.unpack_from('<Q', head, 8)[0]))
else:
    print('compressed')
PY
)"
  if [ "$KERNEL_OFFSET" = "compressed" ]; then
    echo "AVISO: $KERNEL_IMG no es un Image ARM64 sin comprimir; uso kernel_offset 0x00080000 (el de la boot stock)."
    KERNEL_OFFSET="0x00080000"
  fi
fi
echo "kernel : $KERNEL_IMG (kernel_offset $KERNEL_OFFSET)"
echo "dtb    : $DTB"
echo "initramfs: $INITRAMFS ($(wc -c < "$INITRAMFS" | tr -d ' ') bytes)"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# 1. DTB empaquetado: copia con linux,initrd-start/end y 128 KB de holgura.
PACKAGED_DTB="$WORK/mt6853-cannong-boot.dtb"
cp -- "$DTB" "$PACKAGED_DTB"
RAMDISK_START="$(printf '0x%x' $((BASE_ADDR + RAMDISK_OFFSET)))"
RAMDISK_END="$(printf '0x%x' $((RAMDISK_START + $(wc -c < "$INITRAMFS"))))"
echo "initrd en /chosen: $RAMDISK_START .. $RAMDISK_END"
fdtput -t x "$PACKAGED_DTB" /chosen linux,initrd-start 0x0 "$RAMDISK_START"
fdtput -t x "$PACKAGED_DTB" /chosen linux,initrd-end 0x0 "$RAMDISK_END"
if [ "$DTB_PAD" != "0" ]; then
  dtc -q -I dtb -O dtb -p "$DTB_PAD" -o "$PACKAGED_DTB.padded" "$PACKAGED_DTB"
  mv -f "$PACKAGED_DTB.padded" "$PACKAGED_DTB"
fi

mkdir -p "$(dirname "$OUT")"
mkbootimg --header_version 2 --pagesize "$PAGESIZE" \
  --base "$BASE_ADDR" --kernel_offset "$KERNEL_OFFSET" \
  --ramdisk_offset "$RAMDISK_OFFSET" --tags_offset "$TAGS_OFFSET" \
  --dtb "$PACKAGED_DTB" --dtb_offset "$DTB_OFFSET" \
  --kernel "$KERNEL_IMG" --ramdisk "$INITRAMFS" --cmdline "$CMDLINE" \
  --output "$OUT"
echo "generado: $OUT ($(wc -c < "$OUT" | tr -d ' ') bytes)"
if command -v unpack_bootimg >/dev/null 2>&1; then
  echo "--- cabecera (unpack_bootimg) ---"
  unpack_bootimg --boot_img "$OUT" 2>&1 | head -25 || true
fi
echo "Esperado (boot stock de cannong): kernel 0x40080000 + text_offset, ramdisk 0x47c80000, tags/dtb 0x4bc80000, header 2, pagesize 2048."
