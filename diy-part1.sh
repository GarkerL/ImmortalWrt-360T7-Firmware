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
# 核心在 Build/Prepare 阶段 wget 官方预编译 aarch64 二进制，不编译源码，无 ABI 兼容问题。
# 上游 Makefile 在二级目录，而 make defconfig 只扫 package/ 一级，故平铺到 package/：
#   easytier-noweb（核心，不含 Web 控制台）、luci-app-easytier（界面）、version.mk
#
# 版本跟随插件仓库的最新正式版 tag（该仓库只对正式版打 tag，2.7 的适配只在 main），
# core 版本从其 version.mk 读取，两者始终同代；否则会出现「老核 + 新壳」启动失败。
ET_REPO_URL="https://github.com/EasyTier/luci-app-easytier"
ET_SRC=/tmp/easytier-openwrt-src

# releases/latest 会 302 到非 prerelease 的最新 tag，读重定向即可，不占 API 限额
ET_TAG="$(curl -fsSI -o /dev/null -w '%{redirect_url}' "$ET_REPO_URL/releases/latest" 2>/dev/null | sed 's#.*/tag/##' || true)"
if ! printf '%s' "${ET_TAG:-}" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+$'; then
  # 兜底：取远端版本号最大的 vX.Y.Z 标签
  echo "releases/latest 未解析到有效 tag（得到 '${ET_TAG:-}'），回退到最大 tag"
  ET_TAG="$(git ls-remote --tags --refs "$ET_REPO_URL.git" \
    | sed 's#.*refs/tags/##' \
    | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' \
    | sort -V | tail -1)"
fi
if ! printf '%s' "$ET_TAG" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+$'; then
  echo "::error::无法确定 EasyTier 插件版本，得到 '$ET_TAG'"
  exit 1
fi

if [ ! -d package/luci-app-easytier ] || [ ! -d package/easytier-noweb ]; then
  rm -rf "$ET_SRC"
  git clone --depth 1 --branch "$ET_TAG" "$ET_REPO_URL.git" "$ET_SRC"
  cp -a "$ET_SRC/easytier-noweb" package/easytier-noweb
  cp -a "$ET_SRC/luci-app-easytier" package/luci-app-easytier
  cp -a "$ET_SRC/version.mk" package/version.mk
  rm -rf "$ET_SRC"
fi

# core 版本以插件包声明的为准
ET_VERSION="$(sed -n 's/^EASYTIER_VERSION=//p' package/version.mk | tr -d '[:space:]')"
if ! printf '%s' "$ET_VERSION" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$'; then
  echo "::error::无法从 package/version.mk 解析 EasyTier 版本，得到 '$ET_VERSION'"
  exit 1
fi
echo "EasyTier 版本对齐：插件 tag=$ET_TAG / core=$ET_VERSION"

# 上游的 -include ../version.mk 在 OpenWrt 上下文里解析不到，会静默回落到硬编码值，
# 故统一改写 PKG_VERSION 并删掉该 include
for mk in package/easytier-noweb/Makefile package/luci-app-easytier/Makefile; do
  [ -f "$mk" ] || continue
  sed -i '/-include .*version\.mk/d' "$mk"
  sed -i "s|^PKG_VERSION:=.*$|PKG_VERSION:=$ET_VERSION|" "$mk"
done

# 供 build.yml 校验实际生效的 PKG_VERSION
if [ -n "${GITHUB_ENV:-}" ]; then
  {
    echo "ET_TAG=$ET_TAG"
    echo "ET_VERSION=$ET_VERSION"
  } >> "$GITHUB_ENV"
fi
