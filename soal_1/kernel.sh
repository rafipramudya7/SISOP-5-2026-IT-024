#!/bin/bash

DIR=$(dirname "$(realpath "$0")")
OSBOOT="$DIR/osboot"
CONFIG="$DIR/.config"

mkdir -p "$OSBOOT"

echo "[*] Downloading Linux kernel 6.1.1..."
wget -c https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-6.1.1.tar.xz -P /tmp/

echo "[*] Extracting..."
tar -xf /tmp/linux-6.1.1.tar.xz -C /tmp/

cd /tmp/linux-6.1.1

if [ -f "$CONFIG" ]; then
    echo "[*] Using existing .config..."
    cp "$CONFIG" .config
else
    echo "[*] Generating default config..."
    make defconfig
    cp .config "$CONFIG"
fi

echo "[*] Compiling kernel (ini lama, sabar yaa)..."
make -j$(nproc) bzImage KCFLAGS="-Wno-error"
echo "[*] Copying bzImage to osboot/..."
cp arch/x86/boot/bzImage "$OSBOOT/bzImage"

echo "[+] Done! bzImage ada di osboot/bzImage"