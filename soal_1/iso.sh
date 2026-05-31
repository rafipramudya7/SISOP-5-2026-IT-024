#!/bin/bash

DIR=$(dirname "$(realpath "$0")")
OSBOOT="$DIR/osboot"
ISO_DIR="/tmp/iso_build"
ISO_OUT="$OSBOOT/farewell.iso"

echo "[*] Menyiapkan struktur ISO..."
rm -rf "$ISO_DIR"
mkdir -p "$ISO_DIR/boot/grub"

cp "$OSBOOT/bzImage"   "$ISO_DIR/boot/bzImage"
cp "$OSBOOT/single.gz" "$ISO_DIR/boot/single.gz"
cp "$OSBOOT/multi.gz"  "$ISO_DIR/boot/multi.gz"

cat > "$ISO_DIR/boot/grub/grub.cfg" << 'EOF'
set default=0
set timeout=5

menuentry "Farewell Party - Single User" {
    linux  /boot/bzImage quiet
    initrd /boot/single.gz
}

menuentry "Farewell Party - Multi User" {
    linux  /boot/bzImage quiet
    initrd /boot/multi.gz
}
EOF

echo "[*] Membuat farewell.iso..."
grub-mkrescue -o "$ISO_OUT" "$ISO_DIR" 2>/dev/null

echo "[+] Done!"
ls -lh "$OSBOOT/"