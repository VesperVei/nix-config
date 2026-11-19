# AGENTS.md — docs/ 文档维护协议

本文件是 docs/ 目录的总规则。docs/ 是仓库的**架构知识库**：记录"仓库怎么组织、
每个功能块怎么工作、怎么操作"。改功能后由 AI 做总结，把对应架构内容写入自己的层级。

## 1. 文档地图

```
docs/
├── README.md          # 总索引（每篇一行简介 + 阅读顺序），新文档必须登记于此
├── AGENTS.md          # 本文件：维护协议与写作规范
├── architecture/      # 仓库级架构：跨功能的分层与数据流
│   ├── overview.md        # flake → outputs → lib/vars → modules → home 全链路
│   ├── outputs.md         # 构建出口：genSpecialArgs / macosSystem / mkHome、新增主机流程
│   ├── home-layering.md   # home 四层（base/darwin/linux/hosts）职责与 import 规则
│   └── secrets.md         # agenix + mysecrets 组织方式
├── modules/           # 功能模块文档：一功能一文件
│   ├── nvim.md            # nvf 声明式 Neovim（导览，细节在 home/base/tui/nvim/AGENTS.md）
│   ├── darwin-system.md   # modules/darwin 系统层
│   └── desktop-mode.md    # home/darwin 桌面组件（desktop-mode 脚本等）
├── runbooks/
│   └── build-and-switch.md # 构建/切换/验证操作手册与常见坑
└── pending/           # 已调研未实施的计划
    └── theme-sync.md      # 壁纸→全应用配色联动（macOS 路线调研结论）
```

## 2. 层级职责边界（写文档前先选对层级）

| 层级 | 回答的问题 | 更新时机 |
|---|---|---|
| `architecture/` | 仓库整体怎么组织？数据怎么流？ | 改了 flake/outputs/lib/vars/分层结构 |
| `modules/` | 某功能块内部怎么工作？ | 改了 home/base/** 或 modules/** 里对应功能 |
| `runbooks/` | 怎么构建/切换/验证？ | 流程或验证命令变化 |
| `pending/` | 调研完但还没实施的计划 | 调研完成时写入；实施后移到 modules/ 或 architecture/ 并删除 |

**判断规则**：影响多个功能 → architecture/；只影响一个功能 → modules/；
是操作流程 → runbooks/；还没动手 → pending/。

## 3. 维护协议（改功能后 AI 的工作流）

1. **改完功能 → 找到对应文档 → 更新对应小节**。没有对应文档且值得记录
   （机制复杂/有坑/会被后续遗忘）→ 新建 `modules/<name>.md` 并登记进 README.md。
2. 每篇文档固定三段式（沿用仓库 AGENTS.md 风格）：
   - **入口文件**：路径 + 简短链路
   - **关键机制**：怎么工作（含必要的 nix/lua 片段）
   - **已踩坑**：时序/schema/平台相关的坑，标注"勿再踩"
3. 文档**只描述 what & why**，不复制大段代码；代码看源头，文档讲结构。
4. 新增文档必须在 `README.md` 索引登记；删除文档必须同步移除索引。
5. `pending/` 的计划实施后：把实施结果改写进目标层级文档，然后删除 pending 原文。

## 4. 与各目录 AGENTS.md 的分工

- 各目录 `AGENTS.md`（如 `home/base/tui/nvim/AGENTS.md`）：**agent 工作指令**——
  告诉 agent 在该目录干活时的规则、约束、坑。面向"改代码"。
- `docs/`：**架构知识库**——记录设计与原理。面向"理解仓库"。
- 两者互链不重复：`modules/nvim.md` 链到 nvim 的 AGENTS.md，反之亦然。

## 5. 写作规范

- 中文叙述；代码、路径、标识符、命令用英文
- 路径一律写仓库相对路径（如 `outputs/default.nix`）
- 引用具体代码位置用 `path:line` 格式
- 不写废话 preamble；标题层级最多三级
