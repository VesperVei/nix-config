# 密钥管理（agenix + mysecrets）

## 入口文件

- `secrets/darwin.nix`：darwinModules 中的 agenix 点位声明
- `flake.nix` 的 `mysecrets` input：`git+ssh://github.com/VesperVei/nix-secrets.git`
  （private 仓库，flake = false）

## 关键机制

- **密文仓库**：`~/nix-secrets`（GitHub private），存 age 加密后的 secrets 文件与
  `.agenix` 配置；本仓库只存**点位**（哪个 host 挂载哪个文件）。
- **agenix**（`github:ryantm/agenix`）负责解密挂载，darwin 侧经
  `secrets/darwin.nix` 声明，运行时落到 `/run/agenix/`。
- 解密需要本机私钥（age key）；CI/其他机器无法解密属预期行为。

## 使用流程

```bash
# 改密文（推荐在 Neovim 中浏览/编辑）
nvim
# <leader>aa 浏览；打开后直接编辑；:w 原子加密写回；:AgeClose 安全关闭

# 命令行仍可用，但不再依赖仓库中的局限性别名
cd ~/nix-secrets && agenix -e <secret>.age

# 提交推送密文仓库后，本仓库不需要改（除非新增点位）
```

## 已踩坑

- AI CLI 等 API key 走 `/run/agenix/ai-cli-api-keys.zsh` 之类环境变量注入，
  **严禁**以明文写进任何被 git 跟踪的文件
- `mysecrets` 是 ssh 协议拉取，无权限的环境 eval 会卡/fail——只读 eval 场景
  可用 `--no-write-lock-file` + 已有 lock 缓解
