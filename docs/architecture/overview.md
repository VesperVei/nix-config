# 仓库总览 — flake 到主机的全链路

## 入口文件

`flake.nix` → `outputs/default.nix` → `outputs/<platform>/src/<host>.nix`

## 关键机制

### 数据流

```
flake.nix（inputs：nixpkgs-26.05 / home-manager / nix-darwin / agenix / nvf / mysecrets / llm-agents）
  └─ outputs/default.nix
       ├─ mylib   = import ../lib      （macosSystem / scanPaths / relativeToRoot）
       ├─ myvars  = import ../vars     （username / hostName / system / homeDirectory）
       ├─ genSpecialArgs = inputs // { mylib; myvars; }   ← 所有模块的公共参数
       ├─ mkHome  （Linux 侧 homeManagerConfiguration 工厂）
       ├─ darwin  = outputs/aarch64-darwin  （macbook）
       └─ linux   = outputs/x86_64-linux    （aly-2h2g / ctf-pwn）
```

### 平台出口

- **macOS**（`outputs/aarch64-darwin/src/macbook.nix`）：`mylib.macosSystem` 组装
  `darwinConfigurations.macbook`。darwinModules =
  `secrets/darwin.nix` + `modules/darwin` + `hosts/darwin-macbook`；
  homeModules = `home/hosts/darwin/darwin-macbook.nix`。
- **Linux**（`outputs/x86_64-linux/src/*.nix`）：`mkHome` 组装
  `homeConfigurations."user@host"`，modulePath 指向 `home/hosts/linux/<host>.nix`。

### 参数传递约定

本仓库**没有 `inputs` 总参**。所有模块经 `specialArgs`/`extraSpecialArgs`
（即 `genSpecialArgs` 的结果）拿到：`inputs` 里的各 flake、`mylib`、`myvars`。
模块头直接写 `{ nvf, myvars, ... }:` 解构所需参数。

### 目录速查

| 目录 | 职责 |
|---|---|
| `lib/` | 自研库：macosSystem、scanPaths（自动 import 目录下 nix 文件）、relativeToRoot |
| `vars/` | 全局变量（username、hostName、system、homeDirectory），单一事实来源 |
| `modules/darwin/` | macOS 系统层（nix-core / system / users / artex-vpn），见 modules/darwin-system.md |
| `hosts/darwin-macbook/` | 主机名等 host 级 darwin 设置 |
| `home/` | Home Manager 配置，四层分层，见 home-layering.md |
| `secrets/` | agenix 加密点位，见 secrets.md |
| `outputs/` | flake 出口，见 outputs.md |
| `docs/` | 本知识库 |
| `agents/` | AI 工具文档（opencode permissions / skills 安装） |

## 已踩坑

- **nvf input 故意不 follows nixpkgs**：nvf v26.07 需要较新 nixpkgs（`pnpm_12`），
  本仓库 26.05 稳定版没有，follows 会 eval 报错。flake.nix:34-39 有注释。
- 本仓库 flake source 只含 git 跟踪文件，**新文件需 `git add -N` 才能 eval**。
- `scanPaths` 只收一层目录的 `.nix`（不递归、排除 `default.nix` 本身之外的目录）。
