# darwin 系统层（modules/darwin/）

## 入口文件

`modules/darwin/default.nix`（经 scanPaths 聚合），作为 darwinModules 之一进入
每台 darwin 主机（见 `outputs/aarch64-darwin/src/macbook.nix`）。

## 文件职责

| 文件 | 职责 |
|---|---|
| `nix-core.nix` | Nix 守护进程与设置（substituter、experimental-features 等） |
| `system.nix` | macOS 系统默认值（Dock / Finder / 桌面行为等 defaults） |
| `users.nix` | 用户定义 |
| `artex-vpn.nix` | artex-vpn launchd 服务（frp/openconnect 相关组网，wired per host） |

## 已踩坑

- `system.defaults` 的键名随 macOS 版本变化（nix-darwin 升级后可能 eval 报
  unknown option），升级 nix-darwin 前先查 changelog
- artex-vpn 是 launchd 服务，用户级组件在 `home/base/tui/net/`（frp/openconnect），
  系统层只管服务定义——两层职责勿混
