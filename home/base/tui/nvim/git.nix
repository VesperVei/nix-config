# Git 集成：gitsigns / git-conflict / lazygit。
# h 前缀（hunk 操作）、g 前缀（冲突处理）、<leader>lg（LazyGit）全部沿用原设计。
{
  mkKeymapd,
  mkKeymapr,
  ...
}:
{
  git = {
    enable = true;
    gitsigns.enable = true;
    git-conflict.enable = true;
  };

  keymaps = [
    # ====================== GitSigns（Git 变更）======================
    (mkKeymapd [ "n" ] "]h" "<cmd>lua require('gitsigns').next_hunk()<CR>" "跳转到下一个变更块")
    (mkKeymapd [ "n" ] "[h" "<cmd>lua require('gitsigns').prev_hunk()<CR>" "跳转到上一个变更块")
    (mkKeymapd [ "n" ] "<leader>hs" "<cmd>lua require('gitsigns').stage_hunk()<CR>" "暂存当前变更块")
    (mkKeymapd [ "n" ] "<leader>hr" "<cmd>lua require('gitsigns').reset_hunk()<CR>" "撤销当前变更块")
    (mkKeymapd [ "v" ] "<leader>hs"
      "<cmd>lua require('gitsigns').stage_hunk({ vim.fn.line('.'), vim.fn.line('v') })<CR>"
      "暂存所选变更块"
    )
    (mkKeymapd [ "v" ] "<leader>hr"
      "<cmd>lua require('gitsigns').reset_hunk({ vim.fn.line('.'), vim.fn.line('v') })<CR>"
      "撤销所选变更块"
    )
    (mkKeymapd [ "n" ] "<leader>hS" "<cmd>lua require('gitsigns').stage_buffer()<CR>" "暂存当前文件的所有变更")
    (mkKeymapd [ "n" ] "<leader>hR" "<cmd>lua require('gitsigns').reset_buffer()<CR>" "撤销当前文件的所有变更")
    (mkKeymapd [ "n" ] "<leader>hu" "<cmd>lua require('gitsigns').undo_stage_hunk()<CR>" "取消暂存当前变更块")
    (mkKeymapd [ "n" ] "<leader>hp" "<cmd>lua require('gitsigns').preview_hunk()<CR>" "预览当前变更块")
    (mkKeymapd [
      "n"
    ] "<leader>hb" "<cmd>lua require('gitsigns').blame_line({ full = true })<CR>" "查看当前行的完整 Git 归属")
    (mkKeymapd [
      "n"
    ] "<leader>hB" "<cmd>lua require('gitsigns').toggle_current_line_blame()<CR>" "切换当前行 Git 归属显示")
    (mkKeymapd [ "n" ] "<leader>hd" "<cmd>lua require('gitsigns').diffthis()<CR>" "对比当前文件变更")
    (mkKeymapd [ "n" ] "<leader>hD" "<cmd>lua require('gitsigns').diffthis('~')<CR>" "对比当前文件与上一个版本的差异")
    (mkKeymapd [ "o" "x" ] "ih" ":<C-U>Gitsigns select_hunk<CR>" "选择当前变更块")

    # ====================== Git Conflict（Git 冲突处理）======================
    (mkKeymapd [ "n" ] "<leader>go" "<cmd>GitConflictChooseOurs<CR>" "冲突块选择当前分支版本（ours）")
    (mkKeymapd [ "n" ] "<leader>gt" "<cmd>GitConflictChooseTheirs<CR>" "冲突块选择目标分支版本（theirs）")
    (mkKeymapd [ "n" ] "<leader>gb" "<cmd>GitConflictChooseBoth<CR>" "冲突块同时保留双方内容")
    (mkKeymapd [ "n" ] "<leader>g0" "<cmd>GitConflictChooseNone<CR>" "冲突块清空双方内容")
    # 定制行为：跳转冲突块后 zt7<C-y> 置顶并回卷 7 行，顶部留 7 行上下文。
    (mkKeymapr [
      "n"
    ] "<leader>gn" "<Plug>(git-conflict-next-conflict)zt7<C-y>" "跳转到下一个 Git 冲突块，并在顶部保留 7 行上下文")
    (mkKeymapr [
      "n"
    ] "<leader>gp" "<Plug>(git-conflict-prev-conflict)zt7<C-y>" "跳转到上一个 Git 冲突块，并在顶部保留 7 行上下文")
  ];
}
