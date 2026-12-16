# Kernel source for Infinix X695C

Infinix Note 10 Pro (X695C), MT6785 / Helio G95, stock kernel 4.14.186.

## Base

`MiCode/Xiaomi_Kernel_OpenSource` branch `rosemary-r-oss` (Redmi Note 10S).
Same SoC and same 4.14.186 base as the stock X695C kernel. Infinix never
released the X695C kernel source, so the board support was ported onto
this tree using the stock firmware dump
(`android_dump_INFINIX_Infinix-X695C`): `ikconfig` for the config and the
merged base DTB + dtbo overlay for device tree values (gpios, i2c
addresses, charger and battery parameters).

Board: `tran_x695` / PCBA `tran_pcba_h854`, appended DTB `mediatek/x695_h854`.

## What is in here

| Hardware | Status |
| --- | --- |
| MT6785 platform, MT6359 PMIC, MT6360 sub-PMIC/TCPC | from rosemary |
| Panel `nt36672c_fhdp_dsi_cphy_vdo_txd_boe_x695` (1080x2460) | ported driver, compiles |
| Touch Novatek NT36672C on SPI1 | driver already in tree, DTS node + MP criteria from stock; reset/irq gpios carried over from rosemary board file, unverified |
| Cameras: GW1 (`s5kgw1sd`), S5K3P9SP, GC02M1B, OV02B1B | drivers ported, power sequences added. HI1631Q driver included too (alternate front sensor) |
| Camera `gc8034main` | no public source found, not included |
| Charger RT9759 (master/slave) + MT6360 | driver already in tree, DTS nodes and charger/battery values from stock |
| Fingerprint Silead (`tran_fp`, SPI0) | DTS node only, no driver source available |
| NFC, LEDS, vibrator, speaker amp | DTS nodes from stock |

Nothing here has been boot-tested on real hardware yet. Treat it as a
starting point, not a finished port.

## Building

Needs clang-r383902 and the aarch64 gcc-4.9 prebuilt binutils (same
toolchains the tree's `build.config.mtk.aarch64` points at), plus `bc`.

```sh
./build.sh
```

Output: `out/arch/arm64/boot/Image.gz-dtb` plus the separate
`x695_h854.dtb`. When `zip` is available the script also packs
`Mikasa-Kernel-X695C.zip`: an AnyKernel3 flashable zip whose kernel
payload is only `Image.gz-dtb` (the board DTB is appended inside it).
Flash it from a custom recovery that supports A/B slot detection.
The GitHub workflow does the same build in CI and uploads the zip
together with the raw images as artifacts.

For a boot.img the stock device uses header v2, page size 2048,
base `0x40078000`, ramdisk offset `0x07c08000`, tags offset `0x0bc08000`,
cmdline `bootopt=64S3,32N2,64N2`. When flashing a custom kernel keep the
stock `dtbo.img` in mind: on stock firmware some board nodes come from
the dtbo overlay, this tree merges them into the appended DTB instead.

## Sources

- MiCode/Xiaomi_Kernel_OpenSource `rosemary-r-oss`
- excaliburXD/android_dump_INFINIX_Infinix-X695C (stock dump, ikconfig + FDTs)
- lollipop4545/Limea_Kernel-X695D (panel driver, GW1/GC02M1B/OV02B1B drivers)
- realme C11 kernel source (S5K3P9SP driver)
- Transsion-MT6768-Community X663 kernel (HI1631Q driver)
