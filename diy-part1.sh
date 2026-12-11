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

# EasyTier OpenWrt 包（LuCI 界面 + 核心）。
# 核心 Makefile 在 Build/Prepare 阶段 wget 官方预编译的 aarch64 二进制并打包，
# 不是源码编译，因此不存在 21.02 内核/module ABI 兼容问题。
#
# 上游仓库的 Makefile 位于二级子目录（easytier/Makefile 等），而 make defconfig
# 只扫描 package/ 下的一级包目录，所以这里把需要的部分平铺到 package/ 一级：
#   - easytier-noweb      核心（只含 easytier-core / cli，不含 Web 控制台，省空间）
#   - luci-app-easytier   LuCI 界面（LUCI_PKGARCH:=all）
#   - version.mk          三个包共用的版本文件，Makefile 通过 ../version.mk 引用
ET_SRC=/tmp/easytier-openwrt-src
if [ ! -d package/luci-app-easytier ] || [ ! -d package/easytier-noweb ]; then
  rm -rf "$ET_SRC"
  git clone --depth 1 https://github.com/EasyTier/luci-app-easytier.git "$ET_SRC"
  cp -a "$ET_SRC/easytier-noweb" package/easytier-noweb
  cp -a "$ET_SRC/luci-app-easytier" package/luci-app-easytier
  cp -a "$ET_SRC/version.mk" package/version.mk
  rm -rf "$ET_SRC"
fi

# 固定 EasyTier 核心版本到稳定版 2.6.4（上游 version.mk 默认 2.7.0 是预发布版）
if [ -f package/version.mk ]; then
  sed -i 's/^EASYTIER_VERSION=.*/EASYTIER_VERSION=2.6.4/' package/version.mk
fi
