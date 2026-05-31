#!/bin/bash

DIR=$(dirname "$(realpath "$0")")
OSBOOT="$DIR/osboot"
MULTI_DIR="/tmp/multi_fs"

mkdir -p "$OSBOOT"

echo "[*] Membuat struktur direktori..."
rm -rf "$MULTI_DIR"
mkdir -p "$MULTI_DIR"/{bin,dev,proc,sys,etc,tmp,root}
mkdir -p "$MULTI_DIR/home"/{henn,hann,viii,kids}

echo "[*] Install busybox..."
cp $(which busybox) "$MULTI_DIR/bin/busybox"
cd "$MULTI_DIR/bin"
for app in $(busybox --list); do
    ln -sf busybox $app 2>/dev/null
done
cd "$DIR"

echo "[*] Setup users..."
cat > "$MULTI_DIR/etc/passwd" << 'EOF'
root:x:0:0:root:/root:/bin/sh
henn:x:1000:1000::/home/henn:/bin/sh
hann:x:1001:1001::/home/hann:/bin/sh
viii:x:1002:1002::/home/viii:/bin/sh
kids:x:1003:1003::/home/kids:/bin/sh
EOF

cat > "$MULTI_DIR/etc/group" << 'EOF'
root:x:0:
henn:x:1000:
hann:x:1001:
viii:x:1002:
kids:x:1003:
EOF

hash_pass() {
    openssl passwd -6 "$1"
}

cat > "$MULTI_DIR/etc/shadow" << EOF
root:$(hash_pass root123):0:0:99999:7:::
henn:$(hash_pass henn123):0:0:99999:7:::
hann:$(hash_pass hann123):0:0:99999:7:::
viii:$(hash_pass viii123):0:0:99999:7:::
kids:$(hash_pass kids123):0:0:99999:7:::
EOF

echo "[*] Setting permissions..."
chmod 700 "$MULTI_DIR/root"
chmod 1777 "$MULTI_DIR/tmp"
chmod 600 "$MULTI_DIR/etc/shadow"

chmod 700 "$MULTI_DIR/home/henn"
chmod 700 "$MULTI_DIR/home/hann"
chmod 700 "$MULTI_DIR/home/viii"
chmod 700 "$MULTI_DIR/home/kids"

cat > "$MULTI_DIR/etc/profile" << 'EOF'
echo ""
echo "  ______                          _ _   ____            _         "
echo " |  ____|                        | | | |  _ \          | |        "
echo " | |__ __ _ _ __ _____      _____| | | | |_) | __ _ _ __| |_ _   _ "
echo " |  __/ _\` | '__/ _ \ \ /\ / / _ \ | | |  __/ / _\` | '__| __| | | |"
echo " | | | (_| | | |  __/\ V  V /  __/ | | | |  | (_| | |  | |_| |_| |"
echo " |_|  \__,_|_|  \___| \_/\_/ \___|_|_| |_|   \__,_|_|   \__|\__, |"
echo "                                                                __/ |"
echo "                                                               |___/ "
echo ""
echo "Welcome, $(whoami)."
EOF


cat > "$MULTI_DIR/etc/restricted_shell" << 'REOF'
#!/bin/sh
USER=$(whoami)
deny() {
    echo "Permission denied: $1"
    exit 1
}
check_access() {
    case "$USER" in
        root) ;;  # full access
        henn)
            case "$1" in
                /root*) deny "$1" ;;
            esac ;;
        hann)
            case "$1" in
                /root*|/home/henn*) deny "$1" ;;
            esac ;;
        viii)
            case "$1" in
                /root*|/home/henn*|/home/hann*) deny "$1" ;;
            esac ;;
        kids)
            case "$1" in
                /root*|/home/henn*|/home/hann*|/home/viii*) deny "$1" ;;
            esac ;;
    esac
}
exec /bin/sh
REOF
chmod +x "$MULTI_DIR/etc/restricted_shell"

cat > "$MULTI_DIR/init" << 'EOF'
#!/bin/sh
mount -t proc none /proc
mount -t sysfs none /sys
mount -t devtmpfs none /dev 2>/dev/null || mdev -s

# Set ownership home dirs
chown 1000:1000 /home/henn
chown 1001:1001 /home/hann
chown 1002:1002 /home/viii
chown 1003:1003 /home/kids

echo "Welcome to Multi-User Mode"
exec /bin/login
EOF
chmod +x "$MULTI_DIR/init"

echo "[*] Packing ke osboot/multi.gz..."
cd "$MULTI_DIR"
find . | cpio -o -H newc | gzip > "$OSBOOT/multi.gz"

echo "[+] Done! multi.gz ada di osboot/multi.gz"
ls -lh "$OSBOOT/"