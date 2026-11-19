# UI 层：bufferline / lualine / dropbar / noice / which-key / todo-comments。
# bufferline Tab 高亮（TokyoNight 全透明设计）归本模块所有。
{
  lib,
  mkKeymapd,
  toLuaObject,
  ...
}:
let
  inherit (lib.generators) mkLuaInline;
  # Bufferline Tab 视觉 —— TokyoNight Night palette（blue #7aa2f7 主强调、
  # magenta #bb9af7 蓝紫辅助、comment #565f89 未选中、fg_gutter #3b4261 分隔）。
  # Tab 模式：选中 Tab 用主强调指示线 + 亮前景；未选中全部透明背景，靠前景色分层。
  bufferlineHighlights = {
    BufferLineFill = {
      bg = "NONE";
    };
    BufferLineBackground = {
      fg = "#565f89";
      bg = "NONE";
    };
    BufferLineBuffer = {
      fg = "#565f89";
      bg = "NONE";
    };
    BufferLineTab = {
      fg = "#565f89";
      bg = "NONE";
    };
    BufferLineCloseButton = {
      fg = "#565f89";
      bg = "NONE";
    };
    BufferLineModified = {
      fg = "#e0af68";
      bg = "NONE";
    };
    BufferLineModifiedVisible = {
      fg = "#e0af68";
      bg = "NONE";
    };
    BufferLineError = {
      fg = "#f7768e";
      bg = "NONE";
    };
    BufferLineErrorDiagnostic = {
      fg = "#f7768e";
      bg = "NONE";
    };
    BufferLineWarn = {
      fg = "#e0af68";
      bg = "NONE";
    };
    BufferLineWarnDiagnostic = {
      fg = "#e0af68";
      bg = "NONE";
    };
    BufferLineSeparator = {
      fg = "#3b4261";
      bg = "NONE";
    };
    BufferLineSeparatorSelected = {
      fg = "#3b4261";
      bg = "NONE";
    };
    BufferLineSeparatorVisible = {
      fg = "#3b4261";
      bg = "NONE";
    };
    BufferLineTabVisible = {
      fg = "#a9b1d6";
      bg = "NONE";
    };
    BufferLineBufferVisible = {
      fg = "#a9b1d6";
      bg = "NONE";
    };
    BufferLineCloseButtonVisible = {
      fg = "#a9b1d6";
      bg = "NONE";
    };
    BufferLineTabSelected = {
      fg = "#7aa2f7";
      bg = "NONE";
      bold = true;
    };
    BufferLineBufferSelected = {
      fg = "#7aa2f7";
      bg = "NONE";
      bold = true;
    };
    BufferLineCloseButtonSelected = {
      fg = "#7aa2f7";
      bg = "NONE";
    };
    BufferLineModifiedSelected = {
      fg = "#e0af68";
      bg = "NONE";
      bold = true;
    };
    BufferLineIndicatorSelected = {
      fg = "#7aa2f7";
      bg = "NONE";
    };
    BufferLineDuplicate = {
      fg = "#565f89";
      bg = "NONE";
      italic = true;
    };
    BufferLineDuplicateVisible = {
      fg = "#a9b1d6";
      bg = "NONE";
      italic = true;
    };
    BufferLineDuplicateSelected = {
      fg = "#c0caf5";
      bg = "NONE";
      italic = true;
    };
    BufferLineOffset = {
      fg = "#bb9af7";
      bg = "NONE";
    };
    BufferLineOffsetSeparator = {
      fg = "#3b4261";
      bg = "NONE";
    };
  };
in
{
  # ===== 图标（bufferline / lualine / snacks / dropbar 共用）=====
  visuals.nvim-web-devicons.enable = true;

  # ===== 状态栏（lualine）=====
  # theme = "auto"（tokyonight 官方 lualine 主题，蓝主色 #7aa2f7、低饱和分区）。
  statusline.lualine = {
    enable = true;
    setupOpts = {
      options = {
        theme = "auto";
        globalstatus = true;
        icons_enabled = true;
        component_separators = {
          left = "";
          right = "";
        };
        section_separators = {
          left = "";
          right = "";
        };
        disabled_filetypes.statusline = [ "snacks_dashboard" ];
        ignore_focus = [
          "snacks_picker"
          "snacks_picker_input"
          "snacks_picker_list"
        ];
      };
      sections = {
        lualine_a = [
          {
            "__unkeyed-1" = "mode";
            separator = {
              left = "";
            };
            padding = {
              right = 2;
            };
          }
        ];
        lualine_b = [
          {
            "__unkeyed-1" = "branch";
            icon = "";
            color = {
              fg = "#bb9af7";
            };
          }
          {
            "__unkeyed-1" = "diff";
            symbols = {
              added = " ";
              modified = " ";
              removed = " ";
            };
          }
        ];
        lualine_c = [
          {
            # python venv 组件（chenhun.python_venv），仅 py 文件显示；惰性 require。
            # mkLuaInline：lualine 组件为自由 Lua table（含 function），必须内联。
            __unkeyed-1 = mkLuaInline ''
              {
                function() return require('chenhun.python_venv').lualine_component() end,
                color = { fg = '#9ece6a', gui = 'bold' },
                cond = function() return vim.bo.filetype == 'python' end,
              }
            '';
          }
          {
            "__unkeyed-1" = "filename";
            file_status = true;
            path = 1;
            color = {
              fg = "#e0af68";
              gui = "italic";
            };
          }
        ];
        lualine_x = [
          {
            "__unkeyed-1" = "diagnostics";
            symbols = {
              error = " ";
              warn = " ";
              info = " ";
              hint = "󰌵 ";
            };
          }
          {
            "__unkeyed-1" = "filetype";
            colored = true;
            icon_only = false;
            icon = {
              align = "left";
            };
            color = {
              fg = "#7aa2f7";
              gui = "bold";
            };
          }
        ];
        lualine_y = [ { "__unkeyed-1" = "progress"; } ];
        lualine_z = [
          {
            "__unkeyed-1" = "location";
            separator = {
              right = "";
            };
            padding = {
              left = 2;
            };
          }
        ];
      };
    };
  };

  # ===== 顶部 Tab（bufferline）=====
  tabline.nvimBufferline = {
    enable = true;
    setupOpts = {
      options = {
        mode = "tabs";
        diagnostics = "nvim_lsp";
        always_show_bufferline = false;
        separator_style = "slant";
        show_buffer_close_icons = false;
        show_close_icon = false;
        buffer_close_icon = "󰅖";
        modified_icon = "●";

        close_command = mkLuaInline ''
          function(n)
            vim.api.nvim_buf_delete(n, { force = false })
          end
        '';

        right_mouse_command = mkLuaInline ''
          function(n)
            vim.api.nvim_buf_delete(n, { force = false })
          end
        '';

        diagnostics_indicator = mkLuaInline ''
          function(_, _, diag)
            local icons = {
              Error = " ",
              Warn = " ",
            }

            local ret = (diag.error and icons.Error .. diag.error .. " " or "")
              .. (diag.warning and icons.Warn .. diag.warning or "")

            return vim.trim(ret)
          end
        '';

        offsets = [
          {
            # snacks explorer filetype（替代原 NvimTree offset）。
            filetype = "snacks_layout_box";
            text = "File Explorer";
            highlight = "BufferLineOffset";
            text_align = "center";
          }
        ];
      };
    };
  };

  # ===== 顶部面包屑（dropbar）=====
  ui.dropbar-nvim = {
    enable = true;
    setupOpts = {
      icons.enable = true;
    };
  };

  # ===== 消息与通知（noice）=====
  ui.noice.enable = true;

  # ===== 键位提示（which-key）=====
  binds.whichKey = {
    enable = true;
    register = {
      "<leader>f" = "Find";
      "<leader>e" = "Explorer";
      "<leader>g" = "Git";
      "<leader>h" = "Git Hunk";
      "<leader>m" = "Format/Lint";
      "<leader>n" = "Noice";
      "<leader>p" = "Python Venv";
      "<leader>s" = "Split/Suda";
      "<leader>t" = "Tab/Terminal";
      "<leader>u" = "UI Toggles";
      "<leader>w" = "Session";
      "<leader>x" = "Trouble/Diagnostics";
    };
  };

  # ===== TODO 注释高亮 =====
  notes.todo-comments.enable = true;

  # bufferline Tab 高亮 + ColorScheme 自动重放（在其自身重设之后收尾）。
  luaConfigRC.bufferline-highlights = ''
    do
      local hl = ${toLuaObject bufferlineHighlights}
      for k, v in pairs(hl) do vim.api.nvim_set_hl(0, k, v) end
    end
    local group = vim.api.nvim_create_augroup("chenhun_bufferline", { clear = true })
    local function apply()
      local hl = ${toLuaObject bufferlineHighlights}
      for k, v in pairs(hl) do vim.api.nvim_set_hl(0, k, v) end
    end
    -- bufferline 自身在 ColorScheme 中会重设自己的高亮，需在其之后收尾。
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = group,
      desc = "Reapply bufferline tab highlights after colorscheme change",
      callback = function() vim.schedule(apply) end,
    })
  '';
}
