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
| `settings.nix` | options/globals（tabstop=2、scrolloff=999、foldcolumn 等） |
| `keymaps.nix` | 全部快捷键（中文 desc，which-key 显示） |
| `colorscheme.nix` | TokyoNight 唯一声明点 + UI Design System 色板 |
| `ui.nix` | bufferline / lualine / dropbar / noice / which-key / todo-comments |
| `cmp.nix` | blink-cmp（替代 nvim-cmp+lspkind+luasnip） |
| `explorer.nix` | snacks 全家桶（explorer/picker/dashboard） |
| `indent-guides.nix` | Dual Active Indent System（ibl + mini.indentscope） |
| `terminal.nix` | toggleterm + lazygit |
| `git.nix` | gitsigns / git-conflict |
| `lsp.nix` | vim.lsp.servers + treesitter + conform-nvim + nvim-lint |
| `misc.nix` | extraPlugins + rainbow-delimiters + lua 模块预加载 |
| `lua/chenhun/` | 自定义 Lua 模块（python_venv / project_root） |

### 与 flake 的接线

- `nvf` input **不 follows** 本仓库 nixpkgs（v26.07 需要更新 nixpkgs）
- 模块经 `genSpecialArgs` 拿到 `nvf` 参数（本仓库无 `inputs` 总参）
- `imports = [ nvf.homeModules.nvf ]`（旧名 homeManagerModules 已 rename）

### 自定义 Lua 模块通道

nvf 的 `extraLuaFiles` 只 dofile 不进 rtp，无法 `require`。约定：
`lua/chenhun/<name>.lua` → `xdg.configFile` 落到 `$XDG_CONFIG_HOME/nvim/lua/` →
`misc.nix` 的 `luaConfigRC.lua-modules-preload` 统一 append rtp 并 pcall require。
（rtp append 只此一处）

## 已踩坑（顶部摘要，全量见目录 AGENTS.md）

- nvf 顶层是 `programs.nvf.settings.vim`，选项命名与 nixvim 有多处差异
  （`binds.whichKey`、`extraLuaFiles`、server 名等）
- setupOpts 里的 Lua 函数用 `mkLuaInline`；`__raw` 只在少数透传处有效
- LSP server 必须显式写 `filetypes`（nvim 0.12 无 lspconfig 内置默认）
- 折叠：nvf `treesitter.fold` 不设 foldlevel（默认 0 = 全收起），
  已在 `lsp.nix` 补 `FileType` autocmd 设 `foldlevel = 2`
