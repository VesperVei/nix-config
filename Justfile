# Justfile - 用于一键自动化你的 Nix 工作流

# 首次新机器冷启动（空降 nh 丝滑构建）
bootstrap config_name:
    nix run nixpkgs#nh -- home switch . -- "{{config_name}}"

# 先验证主 Mac 的系统和 Home Manager 配置
build:
    darwin-rebuild build --flake .#macbook --no-write-lock-file

# 构建成功后再切换主 Mac 配置
switch: build
    sudo darwin-rebuild switch --flake .#macbook --no-write-lock-file
