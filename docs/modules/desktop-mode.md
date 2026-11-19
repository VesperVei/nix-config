# macOS 桌面组件（home/darwin/）

## 入口文件

`home/darwin/default.nix`（整目录被 `home/hosts/darwin/darwin-macbook.nix` import）。

## 组件清单

| 模块 | 职责 |
|---|---|
| `desktop-mode/` | `desktop-mode` shell 命令：切换工作/娱乐桌面模式（外接屏/布局/应用集） |
| `aerospace/` | AeroSpace 窗口管理器 |
| `sketchybar/` | 菜单栏 |
| `colima.nix` | Docker 后端（colima） |
| `desktop-mode/` 旁的 `README.md` | 模式说明 |

## desktop-mode 机制

`home/darwin/desktop-mode/default.nix`：`writeShellScriptBin` 包装
`desktop-mode.sh` 进 home.packages。脚本本身是纯 shell，改行为改 `.sh` 即可，
无 nix 逻辑。

## 已踩坑

- `home/darwin` 整目录 import = 所有 darwin 主机共享这些组件；主机差异化
  放 `home/hosts/darwin/<host>.nix`
- desktop-mode.sh 依赖的外部命令（如 yabai/aerospace CLI）需在
  `home/base/gui/dev-tools.nix` 或对应位置显式安装，脚本不会自带
