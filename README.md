# Soal 1 - Farewell Party
**Name:** Muhammad Rafi Pramudya Putra 

**NRP : 5027251024**

**Modul:** SISOP Modul 5

---

## Struktur Folder

```
soal_1/
├── .config          
├── backup.sh      
├── iso.sh           
├── kernel.sh       
├── multi.sh        
├── osboot/          
├── qemu.sh          
└── single.sh       
```

---

## Penjelasan Script & Code

### `kernel.sh`

**Fungsi:** Mendownload dan mengkompilasi Linux kernel 6.1.1, output lalu mengkompile dengan gcc versi 12 dan  menyimpan hasil ke ke ke `osboot/bzImage`.

**Penjelasan Code:**

```bash
#!/bin/bash

DIR=$(dirname "$(realpath "$0")")   
OSBOOT="$DIR/osboot"             
CONFIG="$DIR/.config"           


wget -c https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-6.1.1.tar.xz -P /tmp/
tar -xf /tmp/linux-6.1.1.tar.xz -C /tmp/

cd /tmp/linux-6.1.1


if [ -f "$CONFIG" ]; then
    cp "$CONFIG" .config
else
    make defconfig        
    cp .config "$CONFIG"    
fi

make -j$(nproc) bzImage CC=gcc-12 HOSTCC=gcc-12 KCFLAGS="-Wno-error"
cp arch/x86/boot/bzImage "$OSBOOT/bzImage"
```
---

### `single.sh`

**Fungsi:** Membuat single user filesystem sebagai init ramfs menggunakan BusyBox , membuat symlink untuk setiap applet., membuat  username dan password , mengatur permission

**Penjelasan Code:**

```bash
#!/bin/bash

DIR=$(dirname "$(realpath "$0")")
OSBOOT="$DIR/osboot"
SINGLE_DIR="/tmp/single_fs"       #
mkdir -p "$OSBOOT"


rm -rf "$SINGLE_DIR"
mkdir -p "$SINGLE_DIR"/{bin,dev,proc,sys,etc,tmp,root}

cp $(which busybox) "$SINGLE_DIR/bin/busybox"



cd "$SINGLE_DIR/bin"
for app in $(busybox --list); do
    ln -sf busybox $app 2>/dev/null
done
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
mount -t devtmpfs none /dev 2>/dev/null || mdev -s  # Mount /dev atau scan devices
echo "Welcome to Single-User Mode"
exec /bin/sh                     
EOF
chmod +x "$SINGLE_DIR/init"
cd "$SINGLE_DIR"
find . | cpio -o -H newc | gzip > "$OSBOOT/single.gz"
```

**Output:** single.gz

---

### `multi.sh`

**Fungsi:** Membuat multi-user filesystem dengan 5 user, password, dan permission berbeda.

**Penjelasan Code:**

```bash
#!/bin/bash

DIR=$(dirname "$(realpath "$0")")
OSBOOT="$DIR/osboot"
MULTI_DIR="/tmp/multi_fs"

mkdir -p "$OSBOOT"

rm -rf "$MULTI_DIR"
mkdir -p "$MULTI_DIR"/{bin,dev,proc,sys,etc,tmp,root}
mkdir -p "$MULTI_DIR/home"/{henn,hann,viii,kids}

cp $(which busybox) "$MULTI_DIR/bin/busybox"
cd "$MULTI_DIR/bin"
for app in $(busybox --list); do
    ln -sf busybox $app 2>/dev/null
done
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
...
echo ""
echo "Welcome, $(whoami)."   # whoami = nama user yang sedang login
EOF

cat > "$MULTI_DIR/init" << 'EOF'
#!/bin/sh
mount -t proc none /proc
mount -t sysfs none /sys
mount -t devtmpfs none /dev 2>/dev/null || mdev -s

chown 1000:1000 /home/henn
chown 1001:1001 /home/hann
chown 1002:1002 /home/viii
chown 1003:1003 /home/kids

echo "Welcome to Multi-User Mode"
exec /bin/login    #
EOF
chmod +x "$MULTI_DIR/init"
cd "$MULTI_DIR"
find . | cpio -o -H newc | gzip > "$OSBOOT/multi.gz"
```

**Output:** multi.gz 

---

### `iso.sh`

**Fungsi:** Membuat bootable ISO dengan GRUB bootloader yang bisa load single/multi filesystem.

**Penjelasan Code:**

```bash
#!/bin/bash

DIR=$(dirname "$(realpath "$0")")
OSBOOT="$DIR/osboot"
ISO_DIR="/tmp/iso_build"         
ISO_OUT="$OSBOOT/farewell.iso"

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

grub-mkrescue -o "$ISO_OUT" "$ISO_DIR" 2>/dev/null
```

**Output:** farewell.iso

---

### `qemu.sh`

**Fungsi:** Menjalankan OS hasil build menggunakan QEMU emulator.

**Penjelasan Code:**

```bash
#!/bin/bash

DIR=$(dirname "$(realpath "$0")")
OSBOOT="$DIR/osboot"

case "$1" in
    --single)
        qemu-system-x86_64 \
            -kernel "$OSBOOT/bzImage" \
            -initrd "$OSBOOT/single.gz" \
            -append "console=ttyS0 rdinit=/init" \
            -nographic -m 512M
        ;;
    --multi)
        qemu-system-x86_64 \
            -kernel "$OSBOOT/bzImage" \
            -initrd "$OSBOOT/multi.gz" \
            -append "console=ttyS0 rdinit=/init" \
            -nographic -m 512M
        ;;
    --all)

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
```

---

### `backup.sh`

**Fungsi:** Mengarsip semua file output ke `backup.zip` lalu menghapus file aslinya.

**Penjelasan Code:**

```bash
#!/bin/bash

DIR=$(dirname "$(realpath "$0")")
OSBOOT="$DIR/osboot"

cd "$OSBOOT"

zip backup.zip bzImage single.gz multi.gz farewell.iso

rm -f bzImage single.gz multi.gz farewell.iso
```

**Output:** osboot/backup.zip 
---

## Full cara build setup

```bash
bash kernel.sh
bash single.sh

bash multi.sh

bash iso.sh

bash qemu.sh --single
bash qemu.sh --multi
bash qemu.sh --all

bash backup.sh
```

---

## requirment

```bash
sudo apt install -y wget tar gcc-12 make flex bison \
    libssl-dev libelf-dev bc busybox-static \
    grub2-common grub-pc-bin xorriso mtools \
    qemu-system-x86 zip
```

---
# Soal 2 - Assistant's Last Gift


## Struktur Folder

```
soal_2/
├── bochsrc.txt      
├── bootloader.asm   
├── build.sh         
├── kernel.asm       
├── kernel.c         
├── Makefile        
└── README.md
```

---

## Sesi 1 — Penjelasan Code

### `kernel.asm`

**Fungsi:** Entry point kernel setelah bootloader masuk ke segmen kernel. ada 3 fungsi

```asm
bits 16

global _start
global _putInMemory
global _getChar
extern _main
_start:
    cli               
    mov ax, cs
    mov ds, ax
    mov es, ax       
    sti             
    call _main       

.hang:
    jmp .hang        
```
`_start` adalah awal masuk pertama setelah bootloader masuk ke sini. Segment register disamakan dengan CS lalu langsung memanggil `_main`.

---

```asm
_putInMemory:
    push bp
    mov bp, sp
    push ds
    mov ax, [bp+4]   
    mov si, [bp+6]   
    mov cl, [bp+8]  
    mov ds, ax        
    mov [si], cl     
    pop ds
    pop bp
    ret
```
Fungsi ini menulis 1 byte ke alamat memori `segment:address`. Dipakai oleh `printChar` di `kernel.c` untuk menulis ke VGA buffer `0xB800`.

---

```asm
_getChar:
    push bp
    mov bp, sp
    xor ax, ax       
    int 0x16         
    xor ah, ah       
    pop bp
    ret
```
Menggunakan **`INT 0x16`** dengan `AH=0` untuk menunggu input keyboard. CPU akan berhenti di sini sampai ada tombol ditekan, lalu karakter ASCII-nya dikembalikan di `AL`.

---

### `kernel.c`

#### Variabel Global

```c
int cursor = 0;   
char color = 0x07; 
```

---

#### `printChar(c)`

```c
void printChar(char c)
{
    putInMemory(0xB800, cursor * 2,     c);
    putInMemory(0xB800, cursor * 2 + 1, color);
    cursor++;
}
```
VGA text buffer ada di segment `0xB800`. Setiap karakter membutuhkan **2 byte**:
- Byte pertama (`cursor * 2`) ( karakter ASCII )
- Byte kedua (`cursor * 2 + 1`) ( color attribute )

Setelah menulis, cursor maju 1 posisi.

---

#### `newline()`

```c
void newline()
{
    int col = cursor - (cursor / 80) * 80; 
    int spaces = 80 - col;                  /
    int i;
    for (i = 0; i < spaces; i++) {
        putInMemory(0xB800, cursor * 2,     ' ');
        putInMemory(0xB800, cursor * 2 + 1, color);
        cursor++;
    }
}
```
untuk mengatasi newline ,  newline dilakukan dengan **mengisi spasi** sampai cursor mencapai kelipatan 80 berikutnya.

---

#### `printString(str)`

```c
void printString(char *str)
{
    int i = 0;
    while (str[i] != '\0') {
        printChar(str[i]);
        i++;
    }
}
```
Loop karakter per karakter sampai null terminator `'\0'`, panggil `printChar` untuk setiap karakter.

---

#### `clearScreen()`

```c
void clearScreen()
{
    int i;
    color = 0x07;
    for (i = 0; i < 80 * 25; i++) {
        putInMemory(0xB800, i * 2,     ' ');
        putInMemory(0xB800, i * 2 + 1, 0x07);
    }
    cursor = 0;
}
```
Mengisi seluruh 80×25 = 2000 cell VGA dengan spasi dan reset warna ke default. Cursor dikembalikan ke posisi 0.

---

#### `readString(buf)`

```c
void readString(char *buf)
{
    int i = 0;
    char c;
    while (1) {
        c = getChar();
        if (c == '\r' || c == '\n') break;  
        if (c == '\b') {                     
            if (i > 0) {
                i--;
                cursor--;
                putInMemory(0xB800, cursor * 2,     ' ');
                putInMemory(0xB800, cursor * 2 + 1, color);
            }
            continue;
        }
        buf[i++] = c;
        printChar(c);   
    }
    buf[i] = '\0';
}
```
Membaca input satu karakter sekaligus via `getChar()`, echo ke layar, handle backspace dengan menghapus karakter terakhir di buffer dan layar, dan berhenti saat Enter.

---

#### `strcmp(a, b)`

```c
int strcmp(char *a, char *b)
{
    int i = 0;
    while (a[i] != '\0' && b[i] != '\0') {
        if (a[i] != b[i]) return 0;
        i++;
    }
    return (a[i] == '\0' && b[i] == '\0');
}
```
Membandingkan dua string karakter per karakter. Return `1` kalau identik, `0` kalau berbeda. Dibuat manual karena tidak boleh pakai string.h`.

---

#### `startsWith(str, prefix)`

```c
int startsWith(char *str, char *prefix)
{
    int i = 0;
    while (prefix[i] != '\0') {
        if (str[i] != prefix[i]) return 0;
        i++;
    }
    return 1;
}
```
Mengecek apakah `str` diawali dengan `prefix`. Dipakai untuk mendeteksi command yang punya argumen seperti `add 5 3`, `fac 6`, dll.

---

#### `atoi(str)`

```c
int atoi(char *str)
{
    int result = 0;
    int neg = 0;
    int i = 0;
    if (str[0] == '-') { neg = 1; i = 1; }
    while (str[i] >= '0' && str[i] <= '9') {
        result = result * 10 + (str[i] - '0');
        i++;
    }
    if (neg) return -result;
    return result;
}
```
Konversi string ke integer. Trik `str[i] - '0'` mengubah karakter digit ke nilai numeriknya. Support angka negatif. Tidak menggunakan `%` atau `/`.

---

#### `intToString(n, buf)`

```c
void intToString(int n, char *buf)
{
    char tmp[12];
    int i = 0, j = 0, neg = 0;
    if (n == 0) { buf[0] = '0'; buf[1] = '\0'; return; }
    if (n < 0)  { neg = 1; n = -n; }
    while (n > 0) {
        tmp[i++] = '0' + (n - (n / 10) * 10); 
        n = n / 10;
    }
    if (neg) buf[j++] = '-';
    while (i > 0) buf[j++] = tmp[--i];  
    buf[j] = '\0';
}
```
Konversi integer ke string. Karena digit diambil dari belakang, disimpan ke `tmp` dulu lalu dibalik ke `buf`. Trik `n - (n/10)*10` menggantikan operasi `%` yang dilarang.

---

#### `factorial(n)`

```c
int factorial(int n)
{
    int result = 1;
    int i;
    if (n < 0) return 0;
    for (i = 2; i <= n; i++) {
        result = result * i;
        if (result < 0) return -1; 
    }
    return result;
}
```
Hitung faktorial iteratif

---

#### Command Handlers

```c
void handleAdd(char *cmd) { }
void handleSub(char *cmd) {  }
void handleFac(char *cmd) {  }
void handleSeason(char *cmd) { }
void handleTriangle(char *cmd) {  }
void handleHelp()  { }
void handleAbout() {  }
void handleCheck() {  }
```

Semua handler menggunakan `skipSpaces()` dan `skipToken()` untuk navigasi string argumen, lalu `atoi()` untuk konversi angka.



---

#### Shell Loop (`main`)

```c
void main()
{
    char cmd[64];
    clearScreen();
    printString("Welcome to Assistant's Last Gift");
    newline();
    printString("type 'help'");
    newline(); newline();

    while (1) {
        printString("> ");
        readString(cmd);
        newline();

        if      (strcmp(cmd, "check"))          handleCheck();
        else if (strcmp(cmd, "clear"))          { clearScreen(); continue; }
        else if (strcmp(cmd, "about"))          handleAbout();
        else if (strcmp(cmd, "help"))           handleHelp();
        else if (startsWith(cmd, "add "))       handleAdd(cmd);
        else if (startsWith(cmd, "sub "))       handleSub(cmd);
        else if (startsWith(cmd, "fac "))       handleFac(cmd);
        else if (startsWith(cmd, "season "))    handleSeason(cmd);
        else if (startsWith(cmd, "triangle "))  handleTriangle(cmd);
        else printString("unknown command. type 'help'");

        newline();
    }
}
```
Loop tak terbatas untuk command interaktif
