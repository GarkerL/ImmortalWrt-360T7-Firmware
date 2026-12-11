#!/bin/bash
# DIY part 2 —— 在加载 .config 之后、make defconfig 之前运行
# 工作目录：/workdir/openwrt
set -euo pipefail

# 默认网关改成 192.168.6.1（避免和主路由网段冲突）
sed -i 's/192\.168\.1\.1/192.168.6.1/g' ./package/base-files/files/bin/config_generate

# 主机名和固件描述
sed -i 's/hostname="ImmortalWrt"/hostname="360T7"/g' ./package/base-files/files/bin/config_generate
sed -i 's/DISTRIB_DESCRIPTION=.*/DISTRIB_DESCRIPTION="ImmortalWrt 360T7"/g' ./package/base-files/files/etc/openwrt_release

# EasyTier 的包（easytier-noweb + luci-app-easytier）来自本地 package/easytier-openwrt，
# 各自只安装自己的 /etc/init.d/easytier 与 /etc/config/easytier，无同名文件冲突，
# 无需像旧 Tailscale 那样裁剪上游包的 Makefile。
