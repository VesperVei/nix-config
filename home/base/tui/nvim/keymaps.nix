# 全部快捷键 —— 迁移自 chenhun.core.keymaps-cn.lua（feat/nixvim worktree 版本）。
# 中文 desc 全部保留，供 which-key 显示。
# LSP 相关键位（gd/K/<leader>rn 等）原经 LspAttach 注册，这里直接全局声明（nvf 风格）。
{
  mkKeymap,
  mkKeymapd,
  mkKeymaps,
  mkKeymapr,
  ...
}: let
  # treesitter textobjects 包装：无 parser 时 notify 而非抛 E5108（score nil）。
  # mod = select | move；call = 对应模块方法调用（不含 require 前缀）。
  ts = mod: call: "<cmd>lua local ok,p = pcall(vim.treesitter.get_parser, 0); if not (ok and p) then vim.notify('当前文件类型无 treesitter parser，textobject 不可用', vim.log.levels.WARN); else require('nvim-treesitter-textobjects.${mod}').${call} end<CR>";
in {
  keymaps = [
    # ====================== General（通用）======================
    (mkKeymapd ["i"] "jk" "<ESC>" "退出插入模式（jk）")
    (mkKeymapd ["n"] "<leader>as" "<cmd>noautocmd write<CR>" "直接保存（跳过保存自动命令）")
    (mkKeymapd ["n"] "<leader>nh" ":nohl<CR>" "清除搜索高亮")
    (mkKeymapd ["n"] "<leader>+" "<C-a>" "数字加一")
    (mkKeymapd ["n"] "<leader>-" "<C-x>" "数字减一")
    (mkKeymapd ["n"] "<leader>sv" "<C-w>v" "垂直分屏")
    (mkKeymapd ["n"] "<leader>sh" "<C-w>s" "水平分屏")
    (mkKeymapd ["n"] "<leader>se" "<C-w>=" "均分窗口大小")
    (mkKeymapd ["n"] "<leader>sx" "<cmd>close<CR>" "关闭当前分屏")

    # ====================== Tabs（标签页）======================
    (mkKeymapd ["n"] "<leader>to" "<cmd>tabnew<CR>" "新建标签页")
    (mkKeymapd ["n"] "<leader>tx" "<cmd>tabclose<CR>" "关闭当前标签页")
    (mkKeymapd ["n"] "<leader>tn" "<cmd>tabn<CR>" "下一个标签页")
    (mkKeymapd ["n"] "<leader>tp" "<cmd>tabp<CR>" "上一个标签页")
    (mkKeymapd ["n"] "<leader>tf" "<cmd>tabnew %<CR>" "当前文件在新标签页打开")

    # ====================== Auto Session（会话管理）======================
    (mkKeymapd ["n"] "<leader>wr" "<cmd>SessionRestore<CR>" "恢复当前目录的会话")
    (mkKeymapd ["n"] "<leader>ws" "<cmd>SessionSave<CR>" "保存当前目录的会话")
    (mkKeymapd ["n"] "<leader>wf" "<cmd>SessionSearch<CR>" "搜索、恢复或删除已保存会话")

    # ====================== Python Venv（Python 虚拟环境）======================
    (mkKeymapd [
      "n"
    ] "<leader>pv" "<cmd>lua require('chenhun.python_venv').choose_venv()<CR>" "选择 Python 虚拟环境")
    (mkKeymapd [
      "n"
    ] "<leader>pr" "<cmd>lua require('chenhun.python_venv').set_venv(nil)<CR>" "退出当前 Python 虚拟环境")
    (
      mkKeymapd ["n"] "<leader>ps" "<cmd>lua require('chenhun.python_venv').show_session_status()<CR>"
      "查看当前 Neovim 的 Python/LSP 状态"
    )

    # ====================== Inlay Hints（类型提示）======================
    # 仅切换当前 buffer；只有支持 textDocument/inlayHint 的 LSP（如 lua_ls/clangd）会实际显示。
    (
      mkKeymapd ["n"] "<leader>uh"
      "<cmd>lua vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 })<CR>"
      "切换 Inlay Hints 显示"
    )

    # ====================== Dropbar（面包屑导航）======================
    (mkKeymapd ["n"] "<leader>;" "<cmd>lua require('dropbar.api').pick()<CR>" "选择 winbar 中的符号")
    (mkKeymapd ["n"] "[;" "<cmd>lua require('dropbar.api').goto_context_start()<CR>" "跳到当前上下文开头")
    (mkKeymapd ["n"] "];" "<cmd>lua require('dropbar.api').select_next_context()<CR>" "选择下一个上下文")

    # ====================== Noice（消息与通知）======================
    (mkKeymapd ["n"] "<leader>nn" "<cmd>Noice<CR>" "打开 Noice 面板")
    (mkKeymapd ["n"] "<leader>nl" "<cmd>Noice last<CR>" "查看上一条 Noice 消息")
    (mkKeymapd ["n"] "<leader>na" "<cmd>Noice all<CR>" "查看所有 Noice 消息")
    (mkKeymapd ["n"] "<leader>nd" "<cmd>Noice dismiss<CR>" "清除 Noice 通知")

    # ====================== TODO Comments（待办跳转）======================
    (mkKeymapd ["n"] "]t" "<cmd>lua require('todo-comments').jump_next()<CR>" "跳转到下一个 TODO")
    (mkKeymapd ["n"] "[t" "<cmd>lua require('todo-comments').jump_prev()<CR>" "跳转到上一个 TODO")

    # ====================== Substitute（快速替换）======================
    (mkKeymapd ["n"] "s" "<cmd>lua require('substitute').operator()<CR>" "按动作替换文本")
    (mkKeymapd ["n"] "ss" "<cmd>lua require('substitute').line()<CR>" "替换当前行")
    (mkKeymapd ["n"] "S" "<cmd>lua require('substitute').eol()<CR>" "替换至行尾")
    (mkKeymapd ["x"] "s" "<cmd>lua require('substitute').visual()<CR>" "在可视模式下替换")

    # ====================== LazyGit ======================
    # toggleterm 无 :LazyGit 用户命令，nvf 暴露的是函数式 keymap，故直接调用 Terminal 实例。
    (
      mkKeymapd ["n"] "<leader>lg"
      "<cmd>lua require('toggleterm.terminal').Terminal:new({ cmd = 'lazygit', direction = 'float', close_on_exit = true }):toggle()<CR>"
      "打开 LazyGit"
    )

    # ====================== Formatting / Lint（格式化与检查）======================
    (
      mkKeymapd ["n" "v"] "<leader>mp"
      "<cmd>lua require('conform').format({ lsp_fallback = true, async = false, timeout_ms = 1000 })<CR>"
      "格式化当前文件或所选内容"
    )
    # 原 <leader>l 与 <leader>lg（LazyGit）前缀冲突，改到 m 组。
    (mkKeymapd ["n"] "<leader>ml" "<cmd>lua require('lint').try_lint()<CR>" "立即运行当前文件的代码检查")

    # ====================== Treesitter Textobjects（语法对象）======================
    # upstream 重构后 keymap 不再由 nvim-treesitter.configs 生成，改为显式 require 模块。
    # 无 parser 的文件类型下 textobjects 会抛 E5108（score nil），故统一走 ts 包装：
    # 先探 parser，缺失则 notify 提示，否则执行原操作。
    (mkKeymapd ["o" "x"] "af" (ts "select" "select_textobject('@function.outer', 'textobjects')")
      "选择函数外层")
    (mkKeymapd ["o" "x"] "if" (ts "select" "select_textobject('@function.inner', 'textobjects')")
      "选择函数内层")
    (mkKeymapd ["o" "x"] "ac" (ts "select" "select_textobject('@class.outer', 'textobjects')")
      "选择类外层")
    (mkKeymapd ["o" "x"] "ic" (ts "select" "select_textobject('@class.inner', 'textobjects')")
      "选择类内层")
    (mkKeymapd ["o" "x"] "aa" (ts "select" "select_textobject('@parameter.outer', 'textobjects')")
      "选择参数外层")
    (mkKeymapd ["o" "x"] "ia" (ts "select" "select_textobject('@parameter.inner', 'textobjects')")
      "选择参数内层")
    (mkKeymapd ["n" "x" "o"] "]m" (ts "move" "goto_next_start('@function.outer', 'textobjects')")
      "跳到下一个函数开始")
    (mkKeymapd ["n" "x" "o"] "]M" (ts "move" "goto_next_end('@function.outer', 'textobjects')")
      "跳到下一个函数结束")
    (mkKeymapd ["n" "x" "o"] "[m" (ts "move" "goto_previous_start('@function.outer', 'textobjects')")
      "跳到上一个函数开始")
    (mkKeymapd ["n" "x" "o"] "[M" (ts "move" "goto_previous_end('@function.outer', 'textobjects')")
      "跳到上一个函数结束")
    (mkKeymapd ["n" "x" "o"] "]]" (ts "move" "goto_next_start('@class.outer', 'textobjects')")
      "跳到下一个类开始")
    (mkKeymapd ["n" "x" "o"] "][" (ts "move" "goto_next_end('@class.outer', 'textobjects')")
      "跳到下一个类结束")
    (mkKeymapd ["n" "x" "o"] "[[" (ts "move" "goto_previous_start('@class.outer', 'textobjects')")
      "跳到上一个类开始")
    (mkKeymapd ["n" "x" "o"] "[]" (ts "move" "goto_previous_end('@class.outer', 'textobjects')")
      "跳到上一个类结束")

    # ====================== Folding（代码折叠 / nvim-ufo）======================
    # zR/zM/zr/zm 必须重映射：ufo 下原生 zR/zM 会改 foldlevel（=99 是 ufo 工作前提），
    # zm 的原生递增行为也被 closeFoldsWith 替换为「指定层级」语义（支持 1zm/2zm/3zm）。
    # za/zo/zc/zO/zC 保持原生，无须重映射。
    (mkKeymapd ["n"] "zR"
      "<cmd>lua require('ufo').openAllFolds()<CR>"
      "展开全部折叠")
    (mkKeymapd ["n"] "zM"
      "<cmd>lua require('ufo').closeAllFolds()<CR>"
      "收起全部折叠")
    # 数字前缀指定层级：3zm = 收起第四级以下（保留 1-3 级可见）。
    (mkKeymapd ["n"] "zm"
      "<cmd>lua require('ufo').closeFoldsWith(vim.v.count1)<CR>"
      "按指定层级收起（1zm/2zm/3zm）")
    # 展开非指定 kind 的折叠：Python 保留 imports 折叠，其余全开（读 close_fold_kinds_for_ft）。
    (mkKeymapd ["n"] "zr"
      "<cmd>lua require('ufo').openFoldsExceptKinds()<CR>"
      "展开非指定类型折叠（保留 imports 等）")
    # 快捷入口：直接进入三级视图。
    (mkKeymapd ["n"] "<leader>z3"
      "<cmd>lua require('ufo').closeFoldsWith(3)<CR>"
      "切换至三级折叠视图")
    # 折叠导航：跳到上一个/下一个闭合折叠。
    (mkKeymapd ["n"] "[z"
      "<cmd>lua require('ufo').goPreviousClosedFold()<CR>"
      "跳转上一个闭合折叠")
    (mkKeymapd ["n"] "]z"
      "<cmd>lua require('ufo').goNextClosedFold()<CR>"
      "跳转下一个闭合折叠")
    # Peek 预览：光标下有折叠时弹悬浮窗显示内容（q 关闭 / <Tab> 切窗 / <CR> trace）。
    (mkKeymapd ["n"] "<leader>zp"
      "<cmd>lua require('ufo').peekFoldedLinesUnderCursor()<CR>"
      "预览当前折叠内容")

    # ====================== vim suda（提权读写）======================
    (mkKeymapd ["n"] "<leader>sw" "<cmd>SudaWrite<CR>" "sudo 写权限")
    (mkKeymapd ["n"] "<leader>sr" "<cmd>SudaRead<CR>" "sudo 读权限")

    # ====================== LSP（原 LspAttach 内注册，现全局声明）======================
    (mkKeymapd ["n"] "gR" "<cmd>lua Snacks.picker.lsp_references()<CR>" "查看引用（LSP references）")
    (mkKeymapd ["n"] "gD" "<cmd>lua vim.lsp.buf.declaration()<CR>" "跳转到声明")
    (mkKeymapd ["n"] "gd" "<cmd>lua Snacks.picker.lsp_definitions()<CR>" "跳转到定义")
    (mkKeymapd ["n"] "gi" "<cmd>lua Snacks.picker.lsp_implementations()<CR>" "跳转到实现")
    (mkKeymapd ["n"] "gt" "<cmd>lua Snacks.picker.lsp_type_definitions()<CR>" "跳转到类型定义")
    (mkKeymapd ["n" "v"] "<leader>ca" "<cmd>lua vim.lsp.buf.code_action()<CR>" "代码操作（Code Action）")
    (mkKeymapd ["n"] "<leader>rn" "<cmd>lua vim.lsp.buf.rename()<CR>" "重命名符号")
    (mkKeymapd ["n"] "<leader>D" "<cmd>Trouble diagnostics toggle filter.buf=0<CR>" "显示当前文件诊断信息")
    (mkKeymapd ["n"] "<leader>d" "<cmd>lua vim.diagnostic.open_float()<CR>" "显示诊断浮窗")
    (mkKeymapd ["n"] "[d" "<cmd>lua vim.diagnostic.goto_prev()<CR>" "上一个诊断")
    (mkKeymapd ["n"] "]d" "<cmd>lua vim.diagnostic.goto_next()<CR>" "下一个诊断")
    (mkKeymapd ["n"] "K" "<cmd>lua vim.lsp.buf.hover()<CR>" "悬停文档（Hover）")
    (mkKeymapd ["n"] "<leader>rs" "<cmd>LspRestart<CR>" "重启 LSP")
    (mkKeymapd ["n"] "<leader>aa" "<cmd>lua require('chenhun.age').open_picker()<CR>" "浏览受管 AGE 密文")
    (mkKeymapd ["n"] "<leader>ae" ":AgeNew " "新建 AGE 密文")
    (mkKeymapd ["n"] "<leader>ar" "<cmd>AgeRekey<CR>" "重新加密当前 AGE 密文")
    (mkKeymapd ["n"] "<leader>aR" "<cmd>AgeRekeyAll<CR>" "重新加密全部 AGE 密文")
  ];
}
