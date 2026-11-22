# 基础 options / globals —— 迁移自 feat/nixvim worktree 的 nixvim.nix opts 与 chenhun.core.options.lua。
{
  viAlias = false;
  vimAlias = true;

  options = {
    number = true;
    relativenumber = true;
    tabstop = 2;
    shiftwidth = 2;
    expandtab = true;
    autoindent = true;
    wrap = false;
    ignorecase = true;
    smartcase = true;
    cursorline = true;
    termguicolors = true;
    background = "dark";
    signcolumn = "yes";
    backspace = [
      "indent"
      "eol"
      "start"
    ];
    clipboard = "unnamedplus";
    splitright = true;
    splitbelow = true;
    cmdheight = 0;
    showmode = false;
    laststatus = 3;
    updatetime = 180;
    scrolloff = 999;
    iskeyword = "@,48-57,_,192-255";
    # 折叠箭头列：行首显示折叠层级提示（> 收起 / v 展开）。
    foldcolumn = "1";
    # nvim-ufo 前置条件：接管 foldmethod 后需 manual；foldlevel=99 起始全展开，
    # foldlevelstart=99 防止打开文件时整体折叠，由 ufo 按需计算。
    foldmethod = "manual";
    foldlevel = 99;
    foldlevelstart = 99;
    foldenable = true;
  };

  globals = {
    mapleader = " ";
    maplocalleader = " ";
    netrw_liststyle = 3;
  };
}
