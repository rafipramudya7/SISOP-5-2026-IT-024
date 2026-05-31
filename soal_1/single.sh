#!/bin/bash

DIR=$(dirname "$(realpath "$0")")
OSBOOT="$DIR/osboot"
SINGLE_DIR="/tmp/single_fs"

mkdir -p "$OSBOOT"

if ! command -v busybox &>/dev/null; then
    echo "[*] Installing busybox..."
    sudo apt install -y busybox-static
fi

echo "[*] Membuat struktur direktori..."
rm -rf "$SINGLE_DIR"
mkdir -p "$SINGLE_DIR"/{bin,dev,proc,sys,etc,tmp,root}

echo "[*] Install busybox..."
cp $(which busybox) "$SINGLE_DIR/bin/busybox"
cd "$SINGLE_DIR/bin"
for app in $(busybox --list); do
    ln -sf busybox $app 2>/dev/null
done
cd "$DIR"

echo "[*] Setup root user..."
echo "root:x:0:0:root:/root:/bin/sh" > "$SINGLE_DIR/etc/passwd"
echo "root:x:0:" > "$SINGLE_DIR/etc/group"
echo "root::0:0:99999:7:::" > "$SINGLE_DIR/etc/shadow"

chmod 700 "$SINGLE_DIR/root"
chmod 1777 "$SINGLE_DIR/tmp"
chmod 600 "$SINGLE_DIR/etc/shadow"

cat > "$SINGLE_DIR/init" << 'EOF'
#!/bin/sh
mount -t proc none /proc
mount -t sysfs none /sys
mount -t devtmpfs none /dev 2>/dev/null || mdev -s
echo "Welcome to Single-User Mode"
exec /bin/sh
EOF
chmod +x "$SINGLE_DIR/init"

echo "[*] Packing ke osboot/single.gz..."
cd "$SINGLE_DIR"
find . | cpio -o -H newc | gzip > "$OSBOOT/single.gz"

echo "[+] Done! single.gz ada di osboot/single.gz"
ls -lh "$OSBOOT/"