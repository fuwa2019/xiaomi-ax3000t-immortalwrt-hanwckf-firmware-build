#!/bin/sh
set -e

# 1. Add Xiaomi AX3000T MTK U-Boot (hanwckf 112MB ubi) DTS to official ImmortalWrt 24.10
cat << 'EOF' > target/linux/mediatek/dts/mt7981b-xiaomi-mi-router-ax3000t-mtkuboot.dts
// SPDX-License-Identifier: GPL-2.0-or-later OR MIT

/dts-v1/;
#include "mt7981b-xiaomi-mi-router-ax3000t.dtsi"

/ {
	model = "Xiaomi Mi Router AX3000T (MTK U-Boot layout)";
	compatible = "xiaomi,mi-router-ax3000t-mtkuboot", "mediatek,mt7981";
};

&spi_nand {
	mediatek,nmbm;
	mediatek,bmt-max-ratio = <1>;
	mediatek,bmt-max-reserved-blocks = <64>;
	mediatek,bmt-mtd-overridden-oobsize = <64>;
};

&partitions {
	partition@600000 {
		label = "ubi";
		reg = <0x600000 0x7000000>;
	};
};
EOF

# 2. Register xiaomi_mi-router-ax3000t-mtkuboot in filogic.mk
cat << 'EOF' >> target/linux/mediatek/image/filogic.mk

define Device/xiaomi_mi-router-ax3000t-mtkuboot
  DEVICE_VENDOR := Xiaomi
  DEVICE_MODEL := Mi Router AX3000T
  DEVICE_VARIANT := (MTK U-Boot layout)
  DEVICE_DTS := mt7981b-xiaomi-mi-router-ax3000t-mtkuboot
  DEVICE_DTS_DIR := ../dts
  UBINIZE_OPTS := -E 5
  BLOCKSIZE := 128k
  PAGESIZE := 2048
  IMAGE_SIZE := 114688k
  KERNEL_IN_UBI := 1
  DEVICE_PACKAGES := kmod-mt7915e kmod-mt7981-firmware mt7981-wo-firmware
  IMAGES += factory.bin
  IMAGE/factory.bin := append-ubi | check-size $$$$(IMAGE_SIZE)
  IMAGE/sysupgrade.bin := sysupgrade-tar | append-metadata
endef
TARGET_DEVICES += xiaomi_mi-router-ax3000t-mtkuboot
EOF

# 3. Register board in 02_network (LAN/WAN ports + Bdata MAC)
sed -i 's/xiaomi,mi-router-ax3000t|\\/\txiaomi,mi-router-ax3000t-mtkuboot|\\\n\txiaomi,mi-router-ax3000t|\\/' target/linux/mediatek/filogic/base-files/etc/board.d/02_network

# 4. Enable BBR by default
mkdir -p files/etc/sysctl.d
cat << 'EOF' > files/etc/sysctl.d/99-bbr.conf
net.core.default_qdisc=fq_codel
net.ipv4.tcp_congestion_control=bbr
EOF
