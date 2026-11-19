# 构建出口（outputs/）与新增主机流程

## 入口文件

`outputs/default.nix` → `outputs/aarch64-darwin/src/macbook.nix`、`outputs/x86_64-linux/src/*.nix`

## 关键机制

### genSpecialArgs

`outputs/default.nix` 中定义：

```nix
genSpecialArgs = system: inputs // { inherit mylib myvars; };
```

它是所有 darwinModule / homeModule 的公共参数来源。darwin 经
`lib/macosSystem.nix` 传入 `specialArgs` 与 `home-manager.extraSpecialArgs`；
Linux 经 `mkHome` 传入 `extraSpecialArgs`。

### macosSystem（lib/macosSystem.nix）

`darwinSystem` 的薄封装：

- `darwinModules` 直接进 modules
- `homeModules` 非空时追加 home-manager 的 darwin 集成模块，并把
  `homeModules` 挂到 `home-manager.users.<username>.imports`
- 固定 `useGlobalPkgs / useUserPackages = true`，
  `backupFileExtension = "home-manager.backup"`

### mkHome（outputs/default.nix）

Linux 侧 `homeManagerConfiguration` 工厂：接
`{ system, username, homeDirectory, modulePath }`，pkgs 取
`nixpkgs.legacyPackages.<system>`。

### 平台聚合

每个 `outputs/<platform>/default.nix` 把 `src/` 下所有主机配置的
`homeConfigurations` / `darwinConfigurations` mergeAttrsList 后，由
`outputs/default.nix` 汇总到顶层 outputs。

## 如何新增一台主机

**Linux**：

1. `outputs/x86_64-linux/src/<host>.nix`：调 `mkHome`，写 username/homeDirectory/modulePath
2. `home/hosts/linux/<host>.nix`：import 需要的 `../../base/**` / `../../linux/**` 模块
3. （可选）`home/hosts/linux/special/<host>/` 放主机专属覆盖

**macOS**：

1. `vars/default.nix` 加 darwinHostName 等（当前单 mac 假设，多 mac 需扩 vars 结构）
2. `outputs/aarch64-darwin/src/<host>.nix`：仿 macbook.nix 调 `mylib.macosSystem`
3. `hosts/darwin-<name>/`（host 级 darwin 设置）+ `home/hosts/darwin/<host>.nix`
4. 平台 `default.nix` 的 data 列表追加该文件

## 已踩坑

- `outputs/aarch64-darwin/src/*.nix` 的模块头用 `@args` 透传，再 `args // {...}` 调
  macosSystem——不要在中间丢掉 `genSpecialArgs`
- Justfile 的 build/switch 硬编码 `.#macbook`，新增 darwin 主机需同步改 Justfile
