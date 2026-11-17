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
  };

  globals = {
    mapleader = " ";
    maplocalleader = " ";
    netrw_liststyle = 3;
  };
}
