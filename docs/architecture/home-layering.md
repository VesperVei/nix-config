# home/ 四层分层与 import 规则

## 入口文件

`home/hosts/<platform>/<host>.nix` 是每台主机 Home Manager 的唯一入口。

## 分层结构

```
home/
├── base/       跨平台功能模块（core / gui / tui）
├── darwin/     macOS 专属（aerospace / sketchybar / colima / desktop-mode）
├── linux/      Linux 专属
└── hosts/      每主机入口（组合层，只做 import，不放逻辑）
```

### base/（跨平台功能）

| 子目录 | 内容 |
|---|---|
| `core/` | git / fastfetch / docker / nix 基础 |
| `gui/` | kitty / dev-tools |
| `tui/` | zsh / tmux / yazi / eza / net / ctf / editors / **nvim（nvf）** |

### darwin/（macOS 专属）

`home/hosts/darwin/darwin-macbook.nix` 当前 import `../../darwin`（整目录）
加主机特有的 `../../base/tui/net/frp`、`openconnect`。

### hosts/（组合层）

- `hosts/darwin/darwin-macbook.nix`：import 清单，无逻辑
- `hosts/linux/<host>.nix`：同上；`hosts/linux/special/` 放主机覆盖（如 tmux）

## import 规则

1. **依赖方向单向**：`hosts/ → darwin|linux|base`，`darwin|linux → base`。
   base 不得 import darwin/linux/hosts。
2. base 下目录的 `default.nix` 经 `mylib.scanPaths` 或显式 import 聚合，
   新增功能文件放对目录即可被扫入。
3. 主机差异在 `hosts/` 解决，不往 base 里加 `if hostName == ...`。

## 已踩坑

- `home/darwin` 整目录 import 意味着新增 darwin 子模块默认进所有 darwin 主机——
  不想全局生效的放 `hosts/darwin/<host>.nix` 单独 import
