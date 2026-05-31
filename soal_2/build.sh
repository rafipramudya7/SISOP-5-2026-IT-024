#!/bin/bash
set -e

WORKDIR=$(pwd)

dd if=/dev/zero of=floppy.img bs=512 count=2880
echo "created floppy.img"

echo ""

echo ""
nasm -f bin bootloader.asm -o bootloader.bin
echo "bootloader.bin OK"

echo ""
nasm -f as86 kernel.asm -o kernel-asm.o
echo "kernel-asm.o OK"

bcc -ansi -c kernel.c -o kernel.o
echo "kernel.o OK"

ld86 -0 -d \
  -o kernel.bin \
  kernel-asm.o \
  kernel.o

echo "kernel.bin OK"

echo ""
ls -lh bootloader.bin kernel.bin floppy.img

echo ""
dd if=bootloader.bin of=floppy.img bs=512 count=1 conv=notrunc
dd if=kernel.bin of=floppy.img bs=512 seek=1 count=15 conv=notrunc
echo "floppy.img ready"

echo ""
echo "done"
