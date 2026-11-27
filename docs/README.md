# docs/ — 架构知识库索引

维护协议见 [AGENTS.md](AGENTS.md)。按需选层阅读：

## architecture/ — 仓库级架构

| 文档 | 内容 |
|---|---|
| [overview.md](architecture/overview.md) | flake → outputs → lib/vars → modules → home 全链路总览 |
| [outputs.md](architecture/outputs.md) | 构建出口：genSpecialArgs / macosSystem / mkHome、如何新增一台主机 |
| [home-layering.md](architecture/home-layering.md) | home 四层（base/darwin/linux/hosts）职责与 import 规则 |
| [secrets.md](architecture/secrets.md) | agenix + mysecrets 私密信息组织方式 |

## modules/ — 功能模块

| 文档 | 对应代码 | 内容 |
|---|---|---|
| [nvim.md](modules/nvim.md) | `home/base/tui/nvim/` | nvf 声明式 Neovim：目录结构、mkMerge 模式、与 nvf 的接线 |
| [opencode.md](modules/opencode.md) | `home/base/tui/opencode/` | OpenCode V2：声明式配置、权限模型、Agent 与 Ponytail 隔离 |
| [darwin-system.md](modules/darwin-system.md) | `modules/darwin/` | macOS 系统层：nix-core / system / users / artex-vpn |
| [desktop-mode.md](modules/desktop-mode.md) | `home/darwin/desktop-mode/` | desktop-mode 切换脚本等 macOS 桌面组件 |

## runbooks/ — 操作手册

| 文档 | 内容 |
|---|---|
| [build-and-switch.md](runbooks/build-and-switch.md) | bootstrap / build / switch / eval 验证流程与常见坑（代理、LuaRocks、allowUnfree） |

## pending/ — 已调研未实施

| 文档 | 内容 |
|---|---|
| [theme-sync.md](pending/theme-sync.md) | 壁纸 → 全应用配色联动：erinite 仓库调研结论 + macOS 可行路线 |

## 阅读顺序建议

- **新 agent 接手仓库**：overview → home-layering → runbooks
- **新增主机**：outputs
- **改 Neovim**：nvim.md → `home/base/tui/nvim/AGENTS.md`（目录级交接文档）
- **改 OpenCode**：opencode.md → `home/base/tui/opencode/`
- **了解密钥管理**：secrets
