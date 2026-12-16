#!/bin/sh
# Build the X695C kernel. Toolchains are expected in PATH or set with
# CLANG_DIR / GCC49_DIR (the GitHub workflow downloads them).
set -e

cd "$(dirname "$0")"

if [ -n "$CLANG_DIR" ]; then
	export PATH="$CLANG_DIR/bin:$PATH"
fi
if [ -n "$GCC49_DIR" ]; then
	export PATH="$GCC49_DIR/bin:$PATH"
fi

MAKE="make O=out ARCH=arm64 CLANG_TRIPLE=aarch64-linux-gnu- CROSS_COMPILE=aarch64-linux-android- CC=clang LD=ld.lld NM=llvm-nm OBJCOPY=llvm-objcopy"

$MAKE x695c_defconfig
$MAKE -j"$(nproc)" Image.gz-dtb

ls -lh out/arch/arm64/boot/Image.gz-dtb out/arch/arm64/boot/dts/mediatek/x695_h854.dtb

# flashable zip (AnyKernel3), kernel payload is Image.gz-dtb only
if command -v zip >/dev/null 2>&1; then
	cp out/arch/arm64/boot/Image.gz-dtb anykernel/Image.gz-dtb
	( cd anykernel && zip -r9 "../Mikasa-Kernel-X695C.zip" . -x '*.git*' )
	unzip -l Mikasa-Kernel-X695C.zip | grep Image
fi
