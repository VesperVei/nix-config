# UI 层：bufferline / lualine / dropbar / noice / which-key / todo-comments。
# 主题配色走 catppuccin 默认集成，无定制高亮。
{lib, ...}: let
  inherit (lib.generators) mkLuaInline;
in {
  # ===== 图标（bufferline / lualine / snacks / dropbar 共用）=====
  visuals.nvim-web-devicons.enable = true;

  # ===== 状态栏（lualine）=====
  # theme = "auto"：跟随 colorscheme（catppuccin 官方 lualine 主题）。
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
        # 注意：不要禁用 snacks_dashboard —— lualine 在 disabled 文件类型下会直接
        # 把 statusline 清空，dashboard 上就会出现「底部什么都没有」。
        disabled_filetypes.statusline = [];
        ignore_focus = [
          "snacks_picker"
          "snacks_picker_input"
          "snacks_picker_list"
        ];
      };
      sections = {
        lualine_a = [
          {
            "@1" = "mode";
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
            "@1" = "branch";
            icon = "";
          }
          {
            "@1" = "diff";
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
            "@1" = mkLuaInline ''
              function() return require('chenhun.python_venv').lualine_component() end,
              cond = function() return vim.bo.filetype == 'python' end,
            '';
          }
          {
            "@1" = "filename";
            file_status = true;
            path = 1;
          }
        ];
        lualine_x = [
          {
            "@1" = "diagnostics";
            sources = ["nvim_lsp" "nvim_diagnostic"];
            symbols = {
              error = " ";
              warn = " ";
              info = " ";
              hint = "󰌵 ";
            };
            colored = true;
            update_in_insert = false;
            always_visible = false;
          }
          {
            # 当前 buffer 已 attach 的 LSP 名（多个用逗号拼接）。
            # lualine 组件是自由 Lua table（含 function），必须内联。
            "@1" = mkLuaInline ''
              function()
                local excluded = {
                  toggleterm = true,
                  snacks_dashboard = true,
                  NvimTree = true,
                  ["neo-tree"] = true,
                  TelescopePrompt = true,
                }
                if excluded[vim.bo.filetype] then return "" end

                local clients = vim.lsp.get_clients({ bufnr = vim.api.nvim_get_current_buf() })
                local names = {}
                for _, client in ipairs(clients) do
                  table.insert(names, client.name)
                end
                if #names == 0 then return "No Active LSP" end
                return table.concat(names, ", ")
              end,
              icon = " ",
            '';
          }
        ];
        lualine_y = [
          {"@1" = "filetype";}
          {"@1" = "encoding";}
          {"@1" = "progress";}
        ];
        lualine_z = [
          {
            "@1" = "location";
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
        always_show_bufferline = true;
        separator_style = "slant";
        show_buffer_close_icons = false;
        show_close_icon = false;
        buffer_close_icon = "󰅖";
        modified_icon = "●";
        # 顶部是 tab 而不是 buffer 时，始终展示「文件名」并带文件类型图标。
        show_buffer_icons = true;

        # tabs 模式下 bufferline 自己用 tabpage 变量 name 作为标题（默认是 tab 序号）。
        # 这里统一改成「当前 tab 的焦点 buffer 的相对路径」，跨目录同名文件也不会混淆。
        name_formatter = mkLuaInline ''
          function(tab)
            local bufnr = vim.api.nvim_win_get_buf(vim.api.nvim_tabpage_get_win(tab.tabnr))
            local name = vim.api.nvim_buf_get_name(bufnr)
            if name == "" then return nil end
            return vim.fn.fnamemodify(name, ":t")
          end
        '';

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
            text = "Explorer";
            highlight = "BufferLineOffset";
            text_align = "center";
          }
        ];
      };

      # Tab 样式：未选中低饱和、选中用 sky 色 + 粗体，分隔符用 surface1 弱化，
      # 与 catppuccin mocha 的 bufferline 集成保持同一套色板（不做 TokyoNight 回调）。
      highlights = {
        fill = {
          bg = "NONE";
        };
        background = {
          fg = "#6c7086";
          bg = "NONE";
        };
        tab = {
          fg = "#6c7086";
          bg = "NONE";
        };
        tab_selected = {
          fg = "#89dceb";
          bg = "NONE";
          bold = true;
        };
        tab_separator = {
          fg = "#45475a";
          bg = "NONE";
        };
        tab_separator_selected = {
          fg = "#45475a";
          bg = "NONE";
        };
        tab_close = {
          fg = "#f38ba8";
          bg = "NONE";
        };
        modified = {
          fg = "#f9e2af";
          bg = "NONE";
        };
        modified_selected = {
          fg = "#f9e2af";
          bg = "NONE";
          bold = true;
        };
        offset_separator = {
          fg = "#45475a";
          bg = "NONE";
        };
      };
    };
  };

  # ===== 顶部面包屑（dropbar）=====
  ui.dropbar-nvim = {
    enable = true;
    setupOpts = {
      icons.enable = true;
      # path source 默认以窗口 cwd 为基准向上列路径（winbar 会从家目录一路列下来）。
      # 注入 chenhun.project_root（与 snacks picker 同源）：git → LSP → markers → cwd。
      sources.path.relative_to = mkLuaInline ''
        function(buf, win)
          local ok, root = pcall(
            require("chenhun.project_root").get_project_root,
            { bufnr = buf }
          )
          if ok and root then return root end
          local cwd_ok, cwd = pcall(vim.fn.getcwd, win)
          return cwd_ok and cwd or vim.fn.getcwd()
        end
      '';
    };
  };

  # ===== 消息与通知（noice）=====
  ui.noice.enable = true;

  # ===== 代码折叠（nvim-ufo）=====
  # 架构（方案 C）：LSP 主 provider、indent 兜底（ufo 默认链，无需 provider_selector）。
  # - 语义自动折叠：打开文件时只收起 close_fold_kinds_for_ft 指定的 kind（Python imports）。
  # - 层级折叠：1zm/2zm/3zm 走 closeFoldsWith API，不改 foldlevel（避免动态更新重置已展开区域）。
  # 折叠行显示「 󰁂 N 」行数后缀；Peek 悬浮预览键位见 keymaps.nix（<leader>zp）。
  ui.nvim-ufo = {
    enable = true;
    setupOpts = {
      # 展开折叠时的短暂高亮（毫秒，0 = 关闭）。
      open_fold_hl_timeout = 180;

      # ==================== 语义自动折叠 ====================
      # kind 由 LSP server 返回（imports/comment/region），无对应 kind 时规则不生效，
      # 需 :UfoInspect 验证。default = []：注释类不自动收起（含 TODO/设计说明，主动保留）。
      close_fold_kinds_for_ft = {
        default = [];
        python = ["imports"];
      };
      # 不主动收起光标所在行的折叠。
      close_fold_current_line_for_ft.default = false;

      # 接管原生 foldtext（配合 fold_virt_text_handler 渲染）。
      override_foldtext = true;

      # ==================== 折叠行显示（行数后缀）====================
      fold_virt_text_handler = mkLuaInline ''
        function(virtText, lnum, endLnum, width, truncate)
            local newVirtText = {}
            local suffix = (' 󰁂 %d '):format(endLnum - lnum)
            local sufWidth = vim.fn.strdisplaywidth(suffix)
            local targetWidth = width - sufWidth
            local curWidth = 0

            for _, chunk in ipairs(virtText) do
                local chunkText = chunk[1]
                local chunkWidth =
                    vim.fn.strdisplaywidth(chunkText)

                if targetWidth > curWidth + chunkWidth then
                    table.insert(newVirtText, chunk)
                else
                    chunkText = truncate(
                        chunkText,
                        targetWidth - curWidth
                    )

                    local hlGroup = chunk[2]
                    table.insert(newVirtText, {
                        chunkText,
                        hlGroup
                    })

                    chunkWidth =
                        vim.fn.strdisplaywidth(chunkText)

                    if curWidth + chunkWidth < targetWidth then
                        suffix = suffix .. (' '):rep(
                            targetWidth - curWidth - chunkWidth
                        )
                    end

                    break
                end

                curWidth = curWidth + chunkWidth
            end

            table.insert(newVirtText, {
                suffix,
                'MoreMsg'
            })

            return newVirtText
        end
      '';

      # ==================== Peek 预览窗口 ====================
      preview = {
        win_config = {
          border = "rounded";
          winblend = 0;
          winhighlight =
            "Normal:Normal,FloatBorder:FloatBorder,CursorLine:Visual";
          maxheight = 24;
        };
        mappings = {
          scrollU = "<C-u>";
          scrollD = "<C-d>";
          scrollB = "<C-b>";
          scrollF = "<C-f>";

          close = "q";
          switch = "<Tab>";
          trace = "<CR>";
        };
      };
    };
  };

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
      "<leader>z" = "Fold";
    };
  };

  # ===== TODO 注释高亮 =====
  notes.todo-comments.enable = true;
}
