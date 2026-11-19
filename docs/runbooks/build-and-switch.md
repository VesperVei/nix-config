# 构建、切换与验证手册

## 日常流程（Justfile）

```bash
just build     # darwin-rebuild build --flake .#macbook
just switch    # build + sudo darwin-rebuild switch
```

首次新机器冷启动：

```bash
just bootstrap <config_name>   # nix run nixpkgs#nh -- home switch
```

## eval 验证（agent 可跑，快）

```bash
cd ~/nix-config/.worktrees/nix-config-nvf
NIXPKGS_ALLOW_UNFREE=1 nix eval --impure --no-update-lock-file \
  '.#darwinConfigurations.macbook.config.home-manager.users.zaochuan.programs.nvf.settings.vim' \
  --json --apply 'v: builtins.attrNames v'
```

## build（慢，交给用户跑 nh / darwin-rebuild）

```bash
NIXPKGS_ALLOW_UNFREE=1 nix build --impure --no-update-lock-file --print-out-paths \
  '.#darwinConfigurations.macbook.config.home-manager.users.zaochuan.home.activationPackage'
```

## headless 冒烟（build 完成后）

```bash
G=<build 输出的 generation 路径>
TMP=$(mktemp -d); mkdir -p $TMP/data
cd $TMP && XDG_CONFIG_HOME=$G/home-files/.config XDG_DATA_HOME=$TMP/data HOME=$TMP \
  $G/home-path/bin/nvim --headless "+lua io.stderr:write('OK\n')" "+qa!" 2>&1
```

## 环境约束

| 项 | 值 |
|---|---|
| `NIXPKGS_ALLOW_UNFREE=1` | build/eval 必需 |
| `--impure` | nvf eval 必需 |
| 代理 `127.0.0.1:6152`（Surge） | LuaRocks 等网络拉包走代理 |
| LuaRocks 下载易 SSL 中断 | 重试即可，非配置问题 |

## 已踩坑

- 新文件必须 `git add -N` 才能 eval（flake source 只含 git 跟踪文件）
- nvf 构建（LuaRocks 拉包）很慢且对网络敏感：agent 不要阻塞等待，长构建
  交给用户本机跑
- `nix flake archive --json` 可找 nvf store 路径，用于查 nvf 源码选项
  （`modules/plugins/<类>/<名>/`）
