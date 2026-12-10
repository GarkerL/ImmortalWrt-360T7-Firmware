#!/bin/bash
# DIY part 1 —— 在 feeds update 之前运行
# 工作目录：/workdir/openwrt
set -euo pipefail

# kenzok8/small 提供 OpenClash 及常用插件源
# 工作流随后还会用 OpenClash 官方 latest release 覆盖包定义，这里只保证依赖可解析
if ! grep -q 'kenzok8/small' feeds.conf.default 2>/dev/null; then
  sed -i '$a src-git-full small https://github.com/kenzok8/small' feeds.conf.default
fi
