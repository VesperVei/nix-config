# 计划：壁纸 → 全应用配色联动（macOS）

> 状态：已调研，未实施。调研时间：2026-11。参考：erinite 仓库（`~/.myutils/nixos`）。

## 目标

切换壁纸时，kitty / nvim / 其他 CLI 工具的配色同步从壁纸派生。

## erinite（NixOS 参考仓库）的机制

三层组合，**不是**运行时颜色接口：

1. **构建期生成色板**：每张壁纸一个定义（url/hash/matugen 参数），
   `pkgs.runCommand` 跑 `matugen --dry-run --json` 提取 Material 色彩，
   再由 `lib/color-scheme/matugen-to-base16.py` 重算成 base16 16 色 YAML
   （带对比度保证 `ensure_contrast`，目标 4.5/7.0）。
   关键文件：`wallpapers/lib.nix`、`wallpapers/default.nix`、
   `lib/color-scheme/matugen-to-base16.py`。
2. **Stylix 分发**：base16 + image + polarity 灌进 stylix，由其各 target
   （kitty/firefox/GTK/fcitx5/noctalia…）翻译成对应应用配置。
   关键文件：`os/desktop/stylix.nix`、`home/desktop/stylix.nix`。
3. **specialisation 切换**：每张壁纸 = 一份完整 NixOS specialisation。
   Noctalia 的 `wallpaper_changed` hook → systemd unit
   `erinite-theme-switch@<theme>` → `switch-to-configuration switch`。
   关键文件：`os/desktop/theme-specialisations.nix`、
   `home/desktop/theme-specialisations.nix`。

**注意**：erinite 的 nvim **并未**接入 stylix（`home/desktop/stylix.nix` 中
`# nvf = disabled;` 处于注释状态、nvf theme 块也是注释），它同步的是
kitty/firefox/GTK 等终端外的应用。"nvim 同步换色"在那里实际没实现。

## macOS 侧的限制与可行路线

- 本仓库是 nix-darwin，**没有 NixOS specialisation**（那是 NixOS 专属），
  erinite 的切换机制不能照搬。
- 可选路线：
  - **A：matugen 运行时生成 + 手动重载**——`theme-switch <壁纸>` 脚本生成
    base16，渲染 kitty（`kitty @ set-colors`）与 nvim（写缓存文件 +
    `ChenhunApplyHighlights` 重放）配置。毫秒级切换，但引入运行时状态。
  - **B：Stylix + 多份 home 配置**——引入 `stylix.homeModules.stylix`，
    每壁纸一份配置，切换需重建。最声明式但最重。
  - **C（推荐起步）：只做 kitty + nvim 联动**——引入 matugen，脚本生成
    两段 16 色分别喂 kitty 与 nvim。现有 `colorscheme.nix` 的
    `_G.ChenhunApplyHighlights` ColorScheme 重放机制本就是为动态换色设计的，
    改动最小。

## 待决定的问题

1. 切换要即时生效（A/C）还是重建后生效（B）？
2. 范围：只 kitty+nvim，还是覆盖 yazi/bat/btop？
3. 壁纸来源：本地目录还是远程 URL+hash（如 erinite）？
4. macOS 壁纸本身由谁设置（osascript / 系统设置 / 第三方）？
