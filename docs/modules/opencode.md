# OpenCode V2 — 声明式配置与 Agent 隔离

## 入口文件

`home/base/tui/opencode/default.nix` 生成全局 `opencode.json`，并由 Home Manager
部署全局规则和自定义 Agent：

- `agents/AGENTS.md` → `~/.config/opencode/AGENTS.md`
- `agents/pwn.md` → `~/.config/opencode/agents/pwn.md`
- `home/base/tui/opencode/permissions.nix` → `opencode.json` 的有序权限规则

OpenCode 程序本身来自 `llm-agents` input；版本升级经过 `flake.lock`，运行时自更新关闭。
项目专用 MCP 保留在项目级 `opencode.json`，不放进全局配置。

## 关键机制

### 配置层次

- 内建 `build` 和 `plan` 是 OpenCode 的两个 primary Agent。
- `pwn` 是 `agents/pwn.md` 定义的额外 primary Agent。
- 全局 provider、MCP、插件和权限由 Nix 生成；不要直接修改
  `~/.config/opencode/opencode.json`，该路径是 Nix store symlink。
- API key 只通过 `/run/agenix/ai-cli-api-keys.zsh` 注入环境变量，配置中仅使用
  `{env:...}` 引用。

### Ponytail：完整上游功能 + Agent 范围补丁

`flake.nix` 将 Ponytail v5.3.3 源码作为 non-flake input 锁定。OpenCode 模块用
`pkgs.runCommand` 复制完整上游源码，仅在 V2 的 `addRuleset` 中加入 allowlist：

```js
if (event.agent !== 'build' && event.agent !== 'plan') return;
```

同一个 `addRuleset` 注册到 `context` 和 `compaction`，所以正常请求与上下文压缩都遵守
相同范围：`build`、`plan` 接收 Ponytail ruleset，`pwn` 及其他 Agent 不接收。
补丁使用 `--replace-fail`；上游重构目标代码后构建会失败，避免升级时静默丢失隔离。

插件其余能力不删减：上游 commands、skills、mode 切换和共享资源全部保留。OpenCode V2
的插件与 slash command 注册是全局级别，因此 Ponytail 命令仍可能在 `pwn` 的命令列表中
可见；命令可见不等于 system rules 已注入。Ponytail mode 仍使用上游的全局状态文件
`~/.config/opencode/.ponytail-active`，`build` 与 `plan` 共享当前 mode。

`agents/pwn.md` 另有 `skill ponytail* deny` 作为第二层防线：Pwn Agent 看不到且不能加载
Ponytail skills。Agent rules 注入由插件 allowlist 阻止，skill 使用由 Agent permission 阻止，
两者不可互相替代。

更新 Ponytail 时，先修改 `flake.nix` 中的 tag，再运行：

```bash
nix flake update ponytail
```

更新后必须确认补丁仍能应用，并分别验证 `build`、`plan`、`pwn` 三个 Agent。

### 权限模型

`permissions.nix` 是有序规则列表，最后匹配项生效。外部路径访问分两层：

1. `external_directory` 决定是否允许越过当前工作区边界；
2. `read` / `edit` 再决定目标资源是否可读写。

敏感路径必须同时考虑这两层。`~/nix-secrets/README*` 的 allow 规则位于宽泛 deny
之后；`/run/agenix/*`、SSH key 等敏感内容保持 deny。Shell 权限规则是操作审批策略，
不是进程级安全沙箱。

### 验证

仓库配置可先做隔离求值，检查生成 JSON 的插件路径、权限数量和 Agent 文件；完整收尾验证
使用项目 `AGENTS.md` 中的 Darwin eval 命令。部署由用户执行 `nh`，agent 不运行 switch。

部署后检查 OpenCode 实际加载配置：

```bash
opencode2 debug config
```

再分别新建 `build`、`plan`、`pwn` 会话：前两者应收到 Ponytail ruleset，`pwn` 不应收到，
且不能加载任何 `ponytail*` skill。

## 已踩坑

- OpenCode V2 使用 `plugins`、`permissions`、`shell`、`subagent`；旧模板中的单数
  `permission`、`bash`、`task` 是 V1 字段，勿复制到当前配置。
- `plugins` 是配置层级而非 Agent 字段，不能在 `agents.build` 中挂插件；按 Agent 隔离必须在
  插件 hook 中读取 `event.agent`。
- 只过滤 `context` 不够；`compaction` 也会发起模型请求，必须共用同一过滤函数。
- `skill ponytail* deny` 不能阻止插件注入 system rules；它只控制 skill 的展示与加载。
- Nix store symlink 是部署结果，不要为了热加载手工覆盖；验证完的仓库改动由用户 switch。
