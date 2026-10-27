{mylib, ...}: {
  imports = builtins.filter (module: module != ./net) (mylib.scanPaths ./.);
}
