# ImmortalWrt 360T7 Firmware

360 T7（MT7981，108M UBI）固件云编译，基于 [hanwckf/immortalwrt-mt798x](https://github.com/hanwckf/immortalwrt-mt798x) `openwrt-21.02` 分支。

## 固件特性

- 内核 5.4，闭源 mt_wifi 驱动（保留 WED / WARP / 硬件 NAT）
- **代理只保留 OpenClash**（编译时拉取官方 latest release，tag 与包版本强校验；其余代理/分流工具显式关闭，配置校验会拦截）
- **WireGuard**：LuCI 界面 + 内核模块 + `wg` 命令行
- **EasyTier（跟随插件仓库最新正式版）+ LuCI 界面**：官方 OpenWrt 包（`easytier-noweb` 核心 + `luci-app-easytier`），VPN 菜单下可图形化组网，支持子网代理 / WireGuard 门户 / KCP；核心版本从插件 tag 的 `version.mk` 读取，两者始终同代；核心为预编译 aarch64 二进制，兼容 21.02
- **WOL 远程唤醒**：LuCI 界面（`etherwake` 发魔术包）
- **MTK 转发加速界面**（`luci-app-turboacc-mtk`）：flow offload 保持关闭，避免绕过 OpenClash 的 tproxy
- 防火墙 fw3 + iptables（与 OpenClash tproxy 兼容）
- 默认网关 `192.168.6.1`，主机名 `360T7`，root 空密码
- 108M UBI 布局，`factory.bin` 与 `sysupgrade.bin`

> **注意**：108M 分区空间紧张。EasyTier（Rust 二进制，`easytier-noweb` 不含 Web 控制台以省空间）+ LuCI + OpenClash + 闭源 mt_wifi 同时打包，若编译触发 `check-size` 超限，需裁剪其他非必要包（见下方"修改固件内容"）。

## 如何使用

1. 打开本仓库的 **Actions** 标签页
2. 左侧选择 **build-360t7**
3. 点击 **Run workflow**，`clean` 保持不勾（首次无需勾）
4. 等待约 1 小时，完成后在 Artifacts 下载 `YYMMDD-OpenWrt-360T7`
5. Release 页也会有带 SHA256SUMS 的固件包

## 文件说明

| 文件 | 作用 |
|---|---|
| `.github/workflows/build.yml` | 云编译流水线：环境、缓存、编译、校验、上传 |
| `config.seed` | 编译配置种子（由上游 `mt7981-ax3000.config` 改成 360T7 单设备） |
| `diy-part1.sh` | feeds 更新前执行：添加 kenzok8/small 源、按插件仓库最新正式版 tag 拉取 EasyTier 包，并从其 `version.mk` 同步 core 版本 |
| `diy-part2.sh` | 配置加载后执行：改默认 IP / hostname |

## 修改固件内容

编辑 `config.seed` 里的 `CONFIG_PACKAGE_xxx=y` 开关，提交后重新 Run。
注意 108M 分区空间有限，别一次加太多插件。

要改默认 IP 或主机名，改 `diy-part2.sh`。

## 刷机注意事项

- 本固件是 **108M UBI 布局**，不要与其他布局的 360T7 固件混刷
- 刷机前备份原厂固件和 EEPROM（art 分区）
- `factory.bin` 从原厂系统或 U-Boot 刷；`sysupgrade.bin` 用于已装 OpenWrt 时升级
- 首次登录后立即设置 root 密码

## 协议

MIT —— 见 [LICENSE](LICENSE)。编译出的固件本身继承上游 GPL-2.0-only 及闭源 mt_wifi 组件的各自协议。
