# AGENTS.md — home/base/tui/nvim/ 模块交接文档

本目录是 nvf（github:notashelf/nvf）声明式 Neovim 配置的宿主，本文件记录模块职责、
时序约束与已踩坑，供后续 agent 接手时参考。全局约束（工作目录/验证命令/流程）见仓库根
AGENTS.md，此处只写本目录特有内容。

## 1. 目录职责（一功能一文件，mkMerge 合并）

所有子文件返回 `programs.nvf.settings.vim` 的片段（**顶层不要包 `vim = {...}`，
文件内键不要带 `vim.` 前缀**），由 `default.nix` 的 `lib.mkMerge` 聚合：

- `default.nix`：入口。定义键位工厂（`mkKeymap/mkKeymapd/mkKeymaps/mkKeymapr/mkKeymapf`）
  与 `toLuaObject`（`nvf.lib.nvim.lua`），经 `arg` 闭包下发；`xdg.configFile` 部署自定义
  Lua 模块；`home.packages`（git/lazygit/ripgrep/fd，snacks picker 与 lazygit 依赖）
- `settings.nix`：options / globals（vimAlias、tabstop=2、scrolloff=999 等）
- `keymaps.nix`：全部快捷键（中文 desc 全保留，迁移自 chenhun.core.keymaps-cn.lua）
- `colorscheme.nix`：TokyoNight 唯一声明点 + UI Design System 色板（详见根 AGENTS.md §3）
- `ui.nix`：bufferline / lualine（含 python venv 组件）/ dropbar / noice / which-key /
  todo-comments / nvim-ufo 折叠（方案 C，见 §7）
- `cmp.nix`：blink-cmp（替代 nvim-cmp+lspkind+luasnip），Pmenu/BlinkCmp* 高亮归本文件
- `snacks.nix`：snacks（explorer/picker/dashboard 替代 nvim-tree/telescope/alpha）。
  旧 `explorer.nix` 已合并进本文件，勿再新建 explorer.nix
- `indent-guides.nix`：Dual Active Indent System（ibl + mini.indentscope）
- `terminal.nix`：toggleterm + lazygit（lazygit 归 `terminal.toggleterm`，不在 vim.git！）
- `git.nix`：gitsigns / git-conflict；`<leader>lg` LazyGit
- `lsp.nix`：vim.lsp.servers + languages + treesitter + conform-nvim + nvim-lint + python venv 桥接
- `misc.nix`：extraPlugins（tiny-inline-diagnostic/substitute/auto-session/vim-suda/
  vim-tmux-navigator）+ utility.surround + rainbow-delimiters + luaConfigRC（模块预加载）
- `lua/chenhun/`：自定义 Lua 模块源（见 §3）

会话策略：auto-session 的 create/save/restore **全部关闭**，纯手动（`<leader>w` 前缀）。
自动恢复会导致跨 worktree 串扰 + 已删除文件的残留 buffer。

## 2. 键位工厂（default.nix）

| 工厂 | 用途 |
|---|---|
| `mkKeymap mode key action desc {选项}` | 基础版，可覆盖 silent/noremap |
| `mkKeymapd` | 默认选项 + desc（字符串 RHS） |
| `mkKeymaps` | 无 desc 版 |
| `mkKeymapr` | remap 版（`<Plug>(...)` 需要 `noremap = false`） |
| `mkKeymapf` | Raw Lua 函数版：action 传 **Lua 代码字符串**（`mkLuaInline` 包装），复杂回调用 |

注意：nvf keymap 的 `action` 类型是 `maybeRaw str`，**不能直接放 Nix lambda**；
Lua 函数体必须以字符串形式经 `mkKeymapf` 或 `lib.generators.mkLuaInline` 传入。

## 3. 自定义 Lua 模块（chenhun.*）

nvf 的 `extraLuaFiles` 只逐文件 dofile、不进 rtp、无法 `require`。约定通道：

1. 源码放 `lua/chenhun/<name>.lua`，模块**只 return 一张公开 API 表**（最小公开面）
2. `default.nix` 经 `xdg.configFile."nvim/lua/chenhun/<name>.lua"` 落到
   `$XDG_CONFIG_HOME/nvim/lua/`（注意 nvf wrapper 的 NVIM_APPNAME=nvf，rtp 不含此目录）
3. `misc.nix` 的 `luaConfigRC.lua-modules-preload` **统一**追加
   `vim.opt.runtimepath:append("~/.config/nvim")` 并 `pcall(require, ...)` 各模块
   （rtp append 只此一处，勿在其他文件重复）

现有模块：

- `python_venv.lua`：LspAttach 时给 basedpyright 注入 venv 路径（autocmd 副作用）
- `project_root.lua`：`get_project_root(opts)`，项目根检测
  （git root → LSP root → marker 文件 → cwd 兜底），返回 `(root, method)`；
  opts 支持 `bufnr/path/markers/order/fallback`。markers 等内部工具全 local，勿导出

## 4. LSP（lsp.nix）——filetypes 必须显式声明（重大坑）

nvim 0.12 运行时**不含**内置 lspconfig 定义（runtime 无 `lsp/` 目录），nvf 的
`lsp.servers` 只做「启用 + 覆盖」，不补默认 filetypes。nvim 原生
`vim.lsp.enable()` 语义：**无 filetypes 的 server 会 attach 到任何能解析 root_dir
的缓冲区**（含 toggleterm 终端缓冲区）。

后果实例：nixd 无 filetypes 时 attach 到 toggleterm 终端 buf（无 name、非 file:// URI），
inlay_hint 请求报 `-32602: clangd only supports 'file' URI scheme` 刷屏（nixd 是
clangd fork，报错文案写 clangd）。旧 lspconfig 时代有内置默认 filetypes，所以旧配置
没这问题。

**规则：`lsp.servers.<name>` 必须写全 `filetypes`**，这是唯一事实来源。当前已启用：
nixd(nix) basedpyright(python) lua_ls(lua) bashls(bash/sh/ash/dash)
clangd(c/cpp/objc/objcpp/cuda) emmet_ls marksman terraformls jsonnet_ls dockerls
cmake(cmake) zls tailwindcss eslint；TS/JS 走 `languages.typescript` 的
typescript-language-server preset。

## 5. snacks picker 的 cwd 与项目根（snacks.nix）

snacks picker 的 cwd 默认 `vim.fn.getcwd(0)`（**无项目根检测**）。解决方案是
`setupOpts.picker.config` 全局回调：每次创建 Picker 时，若调用方未显式传 `cwd`，
则注入 `chenhun.project_root.get_project_root()` 的结果。

- 回调里 require 与 get_project_root 包在**同一个 pcall** 中（模块在但检测抛错也不致
  Picker 挂掉）
- `files/grep/grep_word/smart` 等走公共 `opts.cwd` 的源都会被注入；`git_status` 等自带
  `ctx:git_root()` 的源不受影响（预期行为）
- 键位层**不需要**逐个传 cwd，勿再往 `<leader>ff/fs/fc` 加根检测逻辑
- dashboard 打开 picker 时无文件上下文 → 回退 cwd，属正常降级

## 5.0. `explorer.enabled` 是启动链路的唯一开关（重大坑）

**症状**：`v .` 打开目录时退回 netrw 蓝色列表、没有 explorer 侧栏、也没有 dashboard；
但 `<leader>ee` 一切正常。

**根因**：`nvim .` 的启动链路有两处都读 `Snacks.config.explorer.enabled`：

1. `BufEnter` 时 `explorer.setup()` 用 `replace_netrw` 把目录 buffer 换成 explorer ——
   整个 setup 受 `enabled` 门控。注意这个 BufEnter **早于** snacks 自己的 loader 注册，
   所以必须靠顶层 enabled 让 snacks 在早期就接管。
2. `dashboard.setup()` 的放行分支：`argc(-1) == 1 and argv(0) 是目录` 时 skip 掉
   「有参数就不开 dashboard」的检查，前提同样是 `Snacks.config.explorer.enabled == true`。

删掉顶层 `explorer.enabled` 后 → netrw 抢到目录、dashboard 报
`status.reason = "argc(-1) > 0"` 主动放弃。而 `<leader>ee` 直接调 `Snacks.explorer()`，
不经过任何启动期门控，所以**永远正常**——这正是该 bug 的识别指纹。

**规则**：
- `explorer.enabled = true` **必须保留**在 `setupOpts` 顶层。
- 键名是 `enabled`（snacks 统一约定），不是 nvf 模块选项的 `enable`。
- 顶层 `explorer` 只认 `enabled` / `trash`（见 `snacks/explorer/init.lua` 的 defaults）；
  其余行为开关（`auto_close` / `jump.close`）在 `picker.sources.explorer`，放错位置不报错但不生效。

**诊断命令**（真实 TUI 里跑，headless 无效）：
```vim
:lua =Snacks.dashboard.status
" { did_setup = true, opened = false, reason = "argc(-1) > 0" }  ← explorer.enabled 缺失
```

**注意**：dashboard 只在**无参数**启动时出现，`v .` 的正确表现是出 explorer 侧栏，
**不是** dashboard 首页。两者是互斥的启动路径。

## 5.1. Smart Open：explorer 回车的 nvim-tree 式体验

用户要的语义（复刻 nvim-tree window_picker）：文件树对**文件**按 Enter 时，
当前 tab 仅 1 个非 snacks 窗口 → 静默直达；2+ 窗口 → 弹 `asdfghjkl` 字母标签，
选中的窗口被新文件覆盖；**目录**按 Enter → 照常展开/折叠；取消字母选择 → 什么都不打开。

实现（snacks.nix `sources.explorer`）：

- **陷阱：`sources.explorer.confirm` 会被静默丢弃**。explorer 源的 config 回调
  （`snacks/picker/source/explorer.lua` 的 `M.setup`）在用户配置合并之后强制
  `actions.confirm = 内置实现`（目录展开 / 搜索中跳转 / 文件 jump），覆盖用户 confirm。
  **不要**再尝试用 confirm 覆盖 explorer 的回车行为。
- 正确做法（出自 snacks Discussion #2758）：定义**新 action** `smart_open`
  （文件 → `picker:action({"pick_win","jump"})`；目录 → `picker:action("confirm")`），
  再替换 explorer 源内键位：`win.input.keys."<CR>"`、`win.list.keys."<CR>"` 与 `"l"`
  （后两者默认也是 confirm，必须一并替换）。仅 explorer 源内生效，不影响其他 picker。
- `pick_win` 的窗口统计语义：**数的是窗口不是 buffer**（`nvim_tabpage_list_wins`，
  排除浮窗与 snacks filetype）。单窗口多 buffer 的场景不弹字母——这是 snacks 设计，
  nvim-tree 的 window_picker 同样如此（其 `pick_win_id` 单窗口也静默直达）。
- `jump.reuse_win = true`：文件已在当前 tab 某窗口打开时直接复用该窗口。
- 键位绑定里的无键位置值用 `"@1"`（nvf 的 `toLuaObject` 只认 `@` 前缀键；
  `__unkeyed-1` 是 nixvim 语法，nvf 会渲染成字面键导致组件解析失败）。
- 手动等价触发（终端不透传 `<S-CR>` 时的替代命令，等同内置 `<S-CR>` 动作链）：
  `:lua Snacks.picker.get({source="explorer"})[1]:action({"pick_win","jump"})`

## 6. blink-cmp（cmp.nix）——snippet preset

`snippets.preset` 必须与实际安装的 snippet 引擎一致。曾误设 `mini_snippets` 但从未
安装 mini.snippets 插件 → blink 的 `active()` 在**每次 InsertCharPre** 报
`mini.snippets has not been setup` 刷屏。现用 `preset = "default"`（nvim 原生
`vim.snippet`，0.12 内置，无需额外插件）。换 snippet 引擎时记得同步装插件 + setup。

## 7. 其他已踩坑（勿再踩）

- setupOpts 里的 Lua 函数：接受 `luaInline` 类型的用 `lib.generators.mkLuaInline`
  （如 blink 的 draw 组件、snacks 的 picker.config）；`__raw` 只在少数自由格式
  透传处有效
- `snacks` 的 `setupOpts` 是 freeform `attrsOf lua-types.anything`，函数值可以直接
  `mkLuaInline` 塞进去，无需 monkey-patch
- **snacks 全局名是 `Snacks`（大写）**，Lua 里没有 `snacks` 这个全局（只有
  `require("snacks")`）。键位 RHS 写成 `lua snacks.picker.xxx()` 会在按下时报
  `attempt to index global 'snacks'`。同理 `todotrouble` 不存在，正确的是 `TodoTrouble`。
- vim-tmux-navigator 用插件默认 `<C-hjkl>` 键位（勿设
  `vim.g.tmux_navigator_no_mappings = 1`，除非同时在 keymaps.nix 显式补键）
- nixd 的 nixpkgs.expr 指向本仓库 flake（aarch64-darwin + allowUnfree），alejandra 格式化
- 本仓库 flake source 只含 git 跟踪文件，新文件需 `git add -N` 才能 eval
- **which-key 前缀歧义**：nvf 的 `lsp.mappings` / `lsp.trouble.mappings` 默认注册了一整套
  `<leader>l*`，会把 `<leader>lg`（LazyGit）变成歧义前缀导致按键停顿。已在 `lsp.nix` 用
  `= null` 关掉（`mkMappingOption` 是 `nullOr str`）。新增 `<leader>l` 开头的键位前先检查。
- auto-session 已全关自动行为，`<leader>wr/ws/wf/wd` 为手动操作

## 7. 代码折叠（nvim-ufo 方案 C）

架构：ufo 默认 provider 链 `lsp → indent`（**勿再写 provider_selector**，v1 版的自定义
选择器已删）；`settings.nix` 提供 `foldmethod=manual` + `foldlevel=99`（ufo 硬性前提，
`foldlevelstart=99` 防打开时整体折叠）；`lsp.nix` 的 `treesitter.fold` 必须为 `false`。

**语义自动折叠**（`ui.nix`）：`close_fold_kinds_for_ft = { default = []; python = ["imports"]; }`。
kind 由 server 返回（imports/comment/region），不支持时静默不生效 → `:UfoInspect` 验证。
刻意不给 default 加 `comment`：注释常含 TODO/设计说明，主动保留。

**层级折叠**：`foldlevel` 恒 99，`Nzm` → `require('ufo').closeFoldsWith(vim.v.count1)`
（源码语义：先 `%foldclose!` 全收，再开 ≤N 级），不改 foldlevel → ufo 动态更新
（TextChanged/ModeChanged）不会重置已展开区域。`zM` = `closeFoldsWith(0)`。
`zR` = 全开；`zr` = `openFoldsExceptKinds()` 无参 → 读 `close_fold_kinds_for_ft[ft]`
（Python 保留 imports，其余 ft 等于全开）。

键位（keymaps.nix）：`zR/zM/zm/zr/<leader>z3/[z/]z/<leader>zp`，which-key 前缀
`<leader>z = "Fold"`。`za/zo/zc/zO/zC` 原生，无须重映射。Peek 预览窗内
`q` 关闭 / `<Tab>` 切窗 / `<CR>` trace / `<C-u>/<C-d>/<C-b>/<C-f>` 滚动。

**渲染**：折叠行 ` 󰁂 N` 行数后缀（`fold_virt_text_handler`，官方 example.lua 版本，
MoreMsg 高亮）；foldcolumn 图标走 `settings.nix` 的 `fillchars`
（`foldopen:` U+F17C / `foldclose:` U+F160，`foldinner` 是 nvim 0.12 合法键）。

**历史坑（勿再踩）**：
- v1 配置里的 `fold_vtext` **不是 ufo 选项**，纯死代码，已删；正确名是
  `fold_virt_text_handler`，`enable_get_fold_virt_text` 只为给 handler 的 ctx 提供
  折叠内行文本，不改显示则无用，一并删除
- `treesitter.fold = true` 与 ufo 的 foldmethod 抢占（expr vs manual），连同
  `FileType → foldlevel=2` autocmd 一起从 `lsp.nix` 删除——那是 ufo 引入前的旧架构
- nvf 给 nvim-ufo 的 lazy spec 无 event/ft/cmd/keys → **急加载**，全局键位里的
  `require('ufo')` 安全（另有 lzn-auto-require 兜底）
