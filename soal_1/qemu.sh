#!/bin/bash

DIR=$(dirname "$(realpath "$0")")
OSBOOT="$DIR/osboot"

case "$1" in
    --single)
        echo "[*] Booting Single-User filesystem..."
        qemu-system-x86_64 \
            -kernel "$OSBOOT/bzImage" \
            -initrd "$OSBOOT/single.gz" \
            -append "console=ttyS0 rdinit=/init" \
            -nographic -m 512M
        ;;
    --multi)
        echo "[*] Booting Multi-User filesystem..."
        qemu-system-x86_64 \
            -kernel "$OSBOOT/bzImage" \
            -initrd "$OSBOOT/multi.gz" \
            -append "console=ttyS0 rdinit=/init" \
            -nographic -m 512M
        ;;
    --all)
        echo "[*] Booting dari ISO (pilih single/multi di GRUB)..."
        qemu-system-x86_64 \
            -cdrom "$OSBOOT/farewell.iso" \
            -boot d \
            -nographic -m 512M
        ;;
    *)
        echo "Usage: $0 [--single|--multi|--all]"
        exit 1
        ;;
esac