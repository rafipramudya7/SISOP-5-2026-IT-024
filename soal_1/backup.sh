#!/bin/bash

DIR=$(dirname "$(realpath "$0")")
OSBOOT="$DIR/osboot"

echo "[*] Memulai backup..."

cd "$OSBOOT"

zip backup.zip bzImage single.gz multi.gz farewell.iso

rm -f bzImage single.gz multi.gz farewell.iso

echo "[+] Done! Hasil backup ada di osboot/backup.zip"
ls -lh "$OSBOOT/"