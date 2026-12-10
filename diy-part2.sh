#!/bin/bash
# DIY part 2 —— 在加载 .config 之后、make defconfig 之前运行
# 工作目录：/workdir/openwrt
set -euo pipefail

# 默认网关改成 192.168.6.1（避免和主路由网段冲突）
sed -i 's/192\.168\.1\.1/192.168.6.1/g' ./package/base-files/files/bin/config_generate

# 主机名和固件描述
sed -i 's/hostname="ImmortalWrt"/hostname="360T7"/g' ./package/base-files/files/bin/config_generate
sed -i 's/DISTRIB_DESCRIPTION=.*/DISTRIB_DESCRIPTION="ImmortalWrt 360T7"/g' ./package/base-files/files/etc/openwrt_release

# Tailscale LuCI（asvow 版）自带 init.d 与 config 脚本，需移除上游 tailscale 包里的同名文件，
# 否则两个包都装 /etc/init.d/tailscale 与 /etc/config/tailscale，产生冲突
if [ -f feeds/packages/net/tailscale/Makefile ]; then
  sed -i '/\/etc\/init\.d\/tailscale/d;/\/etc\/config\/tailscale/d;' feeds/packages/net/tailscale/Makefile
fi
