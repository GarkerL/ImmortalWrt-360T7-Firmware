#!/bin/bash
# DIY part 1 —— 在 feeds update 之前运行
# 工作目录：/workdir/openwrt
set -euo pipefail

# kenzok8/small 提供 OpenClash 及常用插件源
# 工作流随后还会用 OpenClash 官方 latest release 覆盖包定义，这里只保证依赖可解析
if ! grep -q 'kenzok8/small' feeds.conf.default 2>/dev/null; then
  sed -i '$a src-git-full small https://github.com/kenzok8/small' feeds.conf.default
fi

# Tailscale LuCI 界面：asvow 版是 luci2 架构（适配 21.02），只画界面、依赖官方 tailscale 包
# 仓库已归档但版本稳定，直接放到 package/ 由本地 Makefile 接管
if [ ! -d package/luci-app-tailscale ]; then
  git clone --depth 1 https://github.com/asvow/luci-app-tailscale.git package/luci-app-tailscale
fi
