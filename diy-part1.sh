#!/bin/bash
# DIY part 1 —— 在 feeds update 之前运行
# 工作目录：/workdir/openwrt
set -euo pipefail

# 不引入 kenzok8/small 等第三方 feed。
# 原因：它带入的 luci-app-passwall2 子选项会 select iptables 并 default visible
# depending on firewall4，与 openclash 的 coreutils/iptables 依赖构成 Kconfig 环，
# 导致 make defconfig 段错误（exit 139）。OpenClash 由工作流从官方 release 安装。

# Tailscale LuCI 界面：asvow 版是 luci2 架构（适配 21.02），只画界面、依赖官方 tailscale 包
# 仓库已归档但版本稳定，直接放到 package/ 由本地 Makefile 接管
if [ ! -d package/luci-app-tailscale ]; then
  git clone --depth 1 https://github.com/asvow/luci-app-tailscale.git package/luci-app-tailscale
fi
