# 终端：toggleterm（原设计 <leader>tt 浮动 / <leader>th 水平）。
{ mkKeymapd, ... }: {
  terminal.toggleterm = {
    enable = true;
    lazygit.enable = true;
    setupOpts = {
      direction = "float";
      size = 15;
      open_mapping = null;
    };
  };

  keymaps = [
    (mkKeymapd [ "n" ] "<leader>tt" "<cmd>ToggleTerm direction=float<CR>" "切换浮动终端")
    (mkKeymapd [ "n" ] "<leader>th" "<cmd>ToggleTerm size=15 direction=horizontal<CR>" "切换水平终端")
    (mkKeymapd [ "t" ] "<esc>" "<C-\\><C-n>" "终端 Normal 模式")
  ];
}
