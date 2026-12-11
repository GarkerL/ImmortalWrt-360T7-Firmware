#!/bin/bash
# DIY part 1 —— 在 feeds update 之前运行
# 工作目录：/workdir/openwrt
set -euo pipefail

# 引入 kenzok8/small 第三方 feed（提供更多可用包）。
# 注意：它会带入 luci-app-passwall2，其 Iptables 透明代理子选项 select iptables、
# default visible depending on firewall4，与 openclash 的 coreutils/iptables 依赖
# 构成 Kconfig 环，导致 make defconfig 段错误。
# 处理方式：保留 small feed 的其他包，但在 workflow 的「更新并安装软件源」之后
# 精准删除 passwall2 等冲突包（见 build.yml），从结构里剪断环。
sed -i '$a src-git-full small https://github.com/kenzok8/small' feeds.conf.default

# Tailscale LuCI 界面：asvow 版是 luci2 架构（适配 21.02），只画界面、依赖官方 tailscale 包
# 仓库已归档但版本稳定，直接放到 package/ 由本地 Makefile 接管
if [ ! -d package/luci-app-tailscale ]; then
  git clone --depth 1 https://github.com/asvow/luci-app-tailscale.git package/luci-app-tailscale
fi
