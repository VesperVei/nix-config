# nvf — 声明式 Neovim

> 目录级交接文档（键位工厂细节、LSP filetypes 坑、blink preset 等）见
> `home/base/tui/nvim/AGENTS.md`，本文只讲整体架构。

## 入口文件

`home/base/tui/nvim/default.nix`，被 `home/base/tui` 聚合进 Home Manager。

## 关键机制

### 架构模式

- 用 **nvf**（`github:notashelf/nvf`）替代旧 lazy.nvim / nixvim，声明式生成全部 Neovim 配置
- 「一功能一文件 + mkMerge」：每个子文件返回 `programs.nvf.settings.vim` 的
  **片段**（顶层不包 `vim = {...}`，文件内键不带 `vim.` 前缀），
  `default.nix` 用 `lib.mkMerge` 聚合
- 键位工厂（`mkKeymap/mkKeymapd/mkKeymaps/mkKeymapr/mkKeymapf`）与
  `toLuaObject`（`nvf.lib.nvim.lua`）经 `arg` 闭包下发各子文件

### 文件职责

| 文件 | 职责 |
|---|---|
| `settings.nix` | options/globals（tabstop=2、scrolloff=999、foldcolumn/fillchars、折叠前置选项） |
| `keymaps.nix` | 全部快捷键（中文 desc，which-key 显示） |
| `colorscheme.nix` | TokyoNight 唯一声明点 + UI Design System 色板 |
| `ui.nix` | bufferline / lualine / dropbar / noice / which-key / todo-comments / nvim-ufo 折叠 |
| `cmp.nix` | blink-cmp（替代 nvim-cmp+lspkind+luasnip） |
| `snacks.nix` | snacks 全家桶（explorer/picker/dashboard） |
| `indent-guides.nix` | Dual Active Indent System（ibl + mini.indentscope） |
| `terminal.nix` | toggleterm + lazygit |
| `git.nix` | gitsigns / git-conflict |
| `lsp.nix` | vim.lsp.servers + treesitter + conform-nvim + nvim-lint |
| `misc.nix` | extraPlugins + rainbow-delimiters + lua 模块预加载 |
| `lua/chenhun/` | 自定义 Lua 模块（python_venv / project_root / age） |

### 与 flake 的接线

- `nvf` input **不 follows** 本仓库 nixpkgs：锁定的 main 修订（d38e36c，v26.07 后约
  4 个月）的自制包需要 unstable 才有的 `pnpm_12`；且本配置依赖的
  `ui.dropbar-nvim` / lualine `sections` / `typescript-language-server` 等 API
  也是 tag 后 main 才有（v26.07 tag 用 pnpm_11、指向 26.05，钉 tag 反而 eval 失败）
- 模块经 `genSpecialArgs` 拿到 `nvf` 参数（本仓库无 `inputs` 总参）
- `imports = [ nvf.homeModules.nvf ]`（旧名 homeManagerModules 已 rename）

### 自定义 Lua 模块通道

nvf 的 `extraLuaFiles` 只 dofile 不进 rtp，无法 `require`。约定：
`lua/chenhun/<name>.lua` → `xdg.configFile` 落到 `$XDG_CONFIG_HOME/nvim/lua/` →
`misc.nix` 的 `luaConfigRC.lua-modules-preload` 统一 append rtp 并 pcall require。
（rtp append 只此一处）

### AGE 密文编辑

`lua/chenhun/age.lua` 只接管 `~/nix-secrets/` 下、同时在该仓库
`secrets.nix` 声明的 `.age` 文件。`BufReadCmd` 使用 `age --decrypt` 将明文放入普通
Buffer，`BufWriteCmd` 每次重新求值 `secrets.nix`，使用当前 `publicKeys`/`armor` 参数加密到
同目录临时密文后原子替换原文件；明文不落临时文件。`age` 和 `nix-instantiate` 由
`misc.nix` 的 `vim.extraPackages` 注入 Neovim wrapper。

快捷键和命令：`<leader>aa` 浏览受管密文，`<leader>ae` / `:AgeNew` 新建已在
`secrets.nix` 声明的密文，`<leader>ar` / `:AgeRekey` 重新加密当前文件，
`<leader>aR` / `:AgeRekeyAll` 批量重新加密，`:AgeInfo` 查看元数据，`:AgeClose` 确认后关闭。
秘密 Buffer 禁用 swap/undo、自动格式化、lint 和 LSP attach；仍需注意明文会存在于 Neovim
进程内存、寄存器和可能的剪贴板中。

## 代码折叠（nvim-ufo，方案 C）

`ui.nix` 的 `ui.nvim-ufo` 为唯一折叠声明点，`settings.nix` 提供前置全局选项。

- **数据链**：ufo 默认 provider 链 `lsp → indent`（LSP foldingRange 优先，无 server 回退缩进），无 `provider_selector`。
- **语义自动折叠**：`close_fold_kinds_for_ft = { default = []; python = ["imports"]; }`——打开文件只收起 Python imports。kind 由 LSP server 返回（imports/comment/region），server 不支持则规则静默不生效，用 `:UfoInspect` 验证。
- **层级折叠**：`foldlevel=99` 恒定（ufo 工作前提），`1zm/2zm/3zm` → `closeFoldsWith(N)`（先全收再开 ≤N 级），不动 foldlevel，避免动态更新重置已展开区域。
- **键位**（`keymaps.nix`）：`zR`/`zM` 全开全收、`zr` 展开非指定 kind、`<leader>z3` 三级视图、`[z`/`]z` 折叠导航、`<leader>zp` Peek 悬浮预览（`q`/`<Tab>`/`<CR>`）。`za/zo/zc` 保持原生。
- **视觉**：`fillchars` 配 foldcolumn 图标；折叠行渲染 ` 󰁂 N` 行数后缀（`fold_virt_text_handler`，官方 example.lua 版）。
- **treesitter.fold 必须关闭**（`lsp.nix`）：其 `foldmethod=expr` 与 ufo 的 manual 接管互相抢占；旧的 `FileType → foldlevel=2` autocmd 一并删除（方案 C 打开时只收 imports，不再按深度收起）。

## 已踩坑（顶部摘要，全量见目录 AGENTS.md）

- nvf 顶层是 `programs.nvf.settings.vim`，选项命名与 nixvim 有多处差异
  （`binds.whichKey`、`extraLuaFiles`、server 名等）
- setupOpts 里的 Lua 函数用 `mkLuaInline`；`__raw` 只在少数透传处有效
- LSP server 必须显式写 `filetypes`（nvim 0.12 无 lspconfig 内置默认）
- 折叠：全由 nvim-ufo 接管，`treesitter.fold` 已关闭（foldmethod=expr 与 ufo 冲突）；
  foldlevel 恒 99，层级折叠走 `closeFoldsWith` API 而非改 foldlevel
- AGE 关闭保护可靠覆盖 `:q`、`:wq`、`:qall` 和 `:AgeClose`；Neovim 的
  `:qa!` 是强制路径，不能由 `QuitPre` 安全拦截。普通 `:bdelete` 只能使用
  `:AgeClose` 获得确认，不能在不可取消的 `BufDelete` 事件中伪造保护。
