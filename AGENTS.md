# AGENTS.md — nvf 迁移工作交接文档

本文件为 AI agent 交接上下文。请先完整阅读本文档再开始工作。

## 1. 环境与约束（必须遵守）

- 工作目录（worktree）：`/Users/zaochuan/nix-config/.worktrees/nix-config-nvf`，分支 `feat/nvf`，基于 `develop`
- 原工作区 `/Users/zaochuan/nix-config`（分支 `develop`）**禁止改动**
- `feat/nixvim` worktree（`../nix-config-nixvim`）已**冻结为只读参考**：其 AGENTS.md 记录了 nixvim 时代的时序坑与 UI Design System 色板来源
- 禁止：`git push`、擅自 commit（用户明确要求后才提交）
- `switch`/部署由**用户自己执行**（用户有 `nh`），agent 只做 eval/build 验证
- 用户主语言中文，回复用中文；代码/标识符用英文
- Nix 构建需 `NIXPKGS_ALLOW_UNFREE=1` 和 `--impure`；网络走代理 `127.0.0.1:6152`（Surge），LuaRocks 下载易 SSL 中断，重试即可
- 构建很慢（LuaRocks 拉包），长任务交给用户自己跑 `nh`，agent 不要阻塞等待

## 2. 迁移架构

目标：用 **nvf**（github:notashelf/nvf）替代旧 lazy.nvim 与 nixvim，声明式管理 Neovim。
模式仿 `~/.myutils/nixos`（erinite 仓库）的「一功能一文件 + mkMerge」。

### 目录结构（`home/base/tui/nvim/`）

- `default.nix`：入口。定义键位工厂（`mkKeymap/mkKeymapd/mkKeymaps/mkKeymapr`）与
  `toLuaObject`（来自 `nvf.lib.nvim.lua`，替代 nixvim 的 `lib.nixvim.toLuaObject`），
  经 `arg` 闭包下发；`programs.nvf.settings.vim = lib.mkMerge [(import ./xxx.nix ...) ...]`
- `settings.nix`：options / globals（viAlias=false, vimAlias=true, tabstop=2, scrolloff=999 等）
- `keymaps.nix`：**全部快捷键**（迁移自 chenhun.core.keymaps-cn.lua，中文 desc 全保留）
- `colorscheme.nix`：TokyoNight 唯一声明点 + UI Design System（见 §3）
- `ui.nix`：bufferline / lualine（含 python venv 组件）/ dropbar / noice / which-key /
  todo-comments / nvim-ufo 折叠
- `cmp.nix`：blink-cmp（替代 nvim-cmp+lspkind+luasnip），Pmenu/BlinkCmp* 高亮
- `snacks.nix`：snacks（explorer/picker/dashboard 替代 nvim-tree/telescope/alpha），ASCII header 原样。
  旧 `explorer.nix` 已合并进本文件（勿再新建）。`setupOpts` 顶层必须有
  `explorer.enabled = true`，否则 `nvim .` 退回 netrw 且 dashboard 报 `argc(-1) > 0`
- `indent-guides.nix`：Dual Active Indent System（ibl + nvf 原生 mini.indentscope）
- `terminal.nix`：toggleterm + lazygit（lazygit 归 terminal.toggleterm，不在 vim.git！）
- `git.nix`：gitsigns / git-conflict（h/g 前缀键位）；`<leader>lg` LazyGit
- `lsp.nix`：vim.lsp.servers（nixd flake 感知、basedpyright、lua_ls、ts 用 `typescript-language-server`）
  + languages + treesitter + conform-nvim + nvim-lint（`linters_by_ft` 在顶层）+ python venv LspAttach 桥接
- `misc.nix`：extraPlugins（tiny-inline-diagnostic/substitute/auto-session/vim-suda/vim-tmux-navigator）
  + `utility.surround`（mini.surround 替代 nvim-surround）+ rainbow-delimiters + extraLuaFiles。
  auto-session 的 create/save/restore 全关，纯手动（`<leader>w` 前缀）
- `lua/chenhun/python_venv.lua`：python venv 管理（basedpyright 版，从 nixvim worktree 拷贝）
- `lua/chenhun/project_root.lua`：项目根检测（git → LSP → markers → cwd），供 snacks picker 注入 cwd
- `lua/chenhun/age.lua`：agenix `.age` 密文的透明编辑（BufReadCmd 解密 / BufWriteCmd 加密写回）

### flake 接线

- `flake.nix`：`nvf = { url = "github:notashelf/nvf"; }`——**故意不 follows 本仓库 nixpkgs**！
  nvf v26.07 需要较新 nixpkgs（`pnpm_12`），本仓库 26.05 稳定版没有，follows 会 eval 报错
- 模块经 `genSpecialArgs` 拿到 `nvf` 参数（**本仓库无 `inputs` 总参**，直接 `{nvf, ...}:`）
- `imports = [nvf.homeModules.nvf]`（旧名 homeManagerModules 已 rename）

## 3. UI Design System（完整迁移自 feat/nixvim，配色不变）

TokyoNight Night palette，全部色值定义在 `colorscheme.nix` 的 `let`：
fg #c0caf5 / bgVisual #292e42 / floatBg #16161e（bg_dark 主浮窗）/ floatBgSoft #1a1b26（文档窗）/
floatBorder #3b4261 / accent #7aa2f7（主强调）/ accentAlt #bb9af7 / warm #e0af68 / muted #565f89

- **归属划分**：cmp 菜单高亮在 `cmp.nix`（Pmenu* + BlinkCmp*），bufferline 高亮在 `ui.nix`，
  其余（浮窗/Dropbar/Snacks/WhichKey/Trouble/彩虹括号/IndentGuide*）全部在 `colorscheme.nix`
- **时序**（与 nixvim 等价但机制不同）：
  - nvf `vim.theme.extraConfig` 注入在官方 setup **之前** → 我们完全接管 `require('tokyonight').setup`
    （含 on_colors/on_highlights），官方 setup 幂等
  - earlyHighlights（RainbowDelimiter* / IndentGuide1..7 / MiniIndentscopeSymbol）必须**先于插件
    setup 定义**，否则 ibl/rainbow-delimiters 启动早期引用报 "No highlight group" 硬错误
  - `:colorscheme` 顺序：ColorSchemePre → hi clear → ColorScheme → 自定义组全被清空 →
    `_G.ChenhunApplyHighlights` 重放（ColorScheme autocmd，augroup `chenhun_colorscheme`）
- **Dual Active Indent System**：ibl 静态七层彩虹线（IndentGuide1..7，括号色降一档明度）+
  treesitter scope 粗线（IndentScopeCyan ┃）+ mini.indentscope 光标作用域（│，#4a72c4）。
  mini 在每次 ColorScheme 后重设 Symbol 高亮，`indent-guides.nix` 有自己的 ColorScheme 回调兜底
  （augroup `chenhun_indent_guides`）。
  陷阱保留：`indent_at_cursor = false`（否则行尾光标退化单行 scope）、`n_lines = 500`、
  headless 下 CursorMoved 不触发需 `nvim_exec_autocmds`

## 4. 已踩的坑（nvf schema 相关，勿再踩）

- **nvf 顶层是 `programs.nvf.settings.vim`**，子文件片段直接是其 attrset（不要包 `vim = {...}`），
  文件内键也**不要带 `vim.` 前缀**
- nvf 的 `lib.nixvim` **不存在**，用 `nvf.lib.nvim.lua.toLuaObject`
- setupOpts 里的 Lua 函数：接受 `luaInline` 类型的用 `lib.generators.mkLuaInline`（如 bufferline
  close_command）；`__raw` 只在少数自由格式透传处有效（lualine 组件、mini predicate/animation）
- keymap 无 `remap` 字段，`<Plug>(...)` 映射用 `noremap = false`
- 选项名与 nixvim 不同：`binds.whichKey`（无连字符）、`ui.dropbar-nvim`、`utility.surround`、
  `mini.indentscope`、`terminal.toggleterm.lazygit`、`diagnostics.nvim-lint.linters_by_ft`（顶层）、
  `languages.typescript`（非 ts）、server 名 `typescript-language-server`（非 ts_ls）、
  `extraLuaFiles`（非 extraLuaScripts）
- 本仓库 flake source 只含 git 跟踪文件，新文件需 `git add -N` 才能 eval
- nvf 源码只读参考：`nix flake archive --json` 找 store 路径，`modules/plugins/<类>/<名>/` 查选项

## 5. 验证命令

eval（快，agent 可跑）：

```bash
cd ~/nix-config/.worktrees/nix-config-nvf
NIXPKGS_ALLOW_UNFREE=1 nix eval --impure --no-update-lock-file \
  '.#darwinConfigurations.macbook.config.home-manager.users.zaochuan.programs.nvf.settings.vim' \
  --json --apply 'v: builtins.attrNames v'
```

build（慢，LuaRocks 拉包走代理，**交给用户跑**）：

```bash
NIXPKGS_ALLOW_UNFREE=1 nix build --impure --no-update-lock-file --print-out-paths \
  '.#darwinConfigurations.macbook.config.home-manager.users.zaochuan.home.activationPackage'
```

headless 冒烟（build 完成后）：

```bash
G=<build 输出的 generation 路径>
TMP=$(mktemp -d); mkdir -p $TMP/data
cd $TMP && XDG_CONFIG_HOME=$G/home-files/.config XDG_DATA_HOME=$TMP/data HOME=$TMP \
  $G/home-path/bin/nvim --headless "+lua io.stderr:write('OK\n')" "+qa!" 2>&1
```

## 6. 工作流程要求

- 修 bug 前先用 systematic-debugging 找根因，对照 feat/nixvim worktree 的旧写法
- 修复后必须 eval 通过才报告完成；build 由用户执行
- 汇报格式：问题 → 根因 → 修复 → 验证证据

## 7. 状态（截至最后一次 commit）

### 当前分支：`develop`（此前 `feat/nixage` 的工作已并入，见 git log）

### 已提交（nvim-ufo 方案 C 之前）

```
712b7f8 feat(nvim): wire age module into config
26fef4f feat(nvim): add transparent agenix secret editing
e70c04f fix(nvim): stub out nvf LSP mappings that shadow <leader>lg
8cf5d77 fix(nvim): make auto-session fully manual
e0ef61c feat(nvim): add nvim-ufo folding
606388d fix(nix): route nix-daemon downloads through local proxy
```

### 本轮 commit：nvim-ufo 方案 C（语义自动折叠 + 层级折叠）

- `ui.nix`/`settings.nix`/`keymaps.nix`：语义折叠（Python imports）、层级 zm、
  行数后缀渲染、Peek 预览、fillchars 图标、8 个折叠键位 + `<leader>z` 前缀
- `lsp.nix`：删 `treesitter.fold` 与 `FileType→foldlevel=2` 旧架构（与 ufo 冲突）
- `default.nix`：修复 explorer.nix 已删但仍被 import 的断裂（改为 snacks.nix）
- 文档同步：`AGENTS.md`（根 + nvim 目录）、`docs/modules/nvim.md`
- eval 全量通过；`builtLuaConfigRC` 经 headless nvim 加载无语法错误。
  build/switch 由用户执行后需人工验收：Python imports 自动收起（`:UfoInspect`）、
  `3zm` 层级、`<leader>zp` 预览

### 工作区其余未提交（有意保留，见各自待办）

| 内容 | 文件 | 待办 |
|---|---|---|
| opencode V2 配置 | `home/base/tui/opencode/default.nix`、`agents/pwn.md`、`agents/README.md`、`agents/install-rules.py`、`dev-tools.nix`（opencode→opencode2）、`flake.lock` | 已验证可用（models 可见），待用户复审后单独提交 |

### 诊断提示

headless 下无法验证 dashboard / explorer 启动行为（`snacks.did_setup` 恒为 false，
dashboard 直接报 `reason = "headless"`），必须在真实 TUI 里用 `:lua =Snacks.dashboard.status`。
