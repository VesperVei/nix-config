# OpenCode V2 permission rules, extracted from default.nix.
# Ordered rules; last match wins. external_directory defaults to allow in V2,
# so we ask first, then allow trusted boundaries explicitly.
[
  # 1. All external directory access asks by default
  {action = "external_directory"; resource = "*"; effect = "ask";}
  # 2. Trusted: nix-config readable/writable without prompts
  {action = "external_directory"; resource = "~/nix-config/*"; effect = "allow";}
  {action = "external_directory"; resource = "~/Downloads/ctf/*"; effect = "allow";}
  {action = "external_directory"; resource = "~/Documents/code/*"; effect = "allow";}
  {action = "read"; resource = "~/Downloads/ctf/*"; effect = "allow";}
  {action = "edit"; resource = "~/Downloads/ctf/*"; effect = "allow";}
  {action = "read"; resource = "~/Documents/code/*"; effect = "allow";}
  {action = "edit"; resource = "~/Documents/code/*"; effect = "allow";}
  {action = "read"; resource = "~/nix-config/*"; effect = "allow";}
  {action = "edit"; resource = "~/nix-config/*"; effect = "allow";}
  # 4. Sensitive paths always denied (auxiliary defense line, not a sandbox).
  #    Paths are canonicalized to absolute form before matching, so patterns
  #    must anchor on ~ or /; bare ".ssh/*" would never match.
  {action = "read"; resource = "*.env"; effect = "deny";}
  {action = "read"; resource = "*.env.*"; effect = "deny";}
  {action = "read"; resource = "*.env.example"; effect = "allow";}
  {action = "read"; resource = "*.pem"; effect = "deny";}
  {action = "read"; resource = "*.key"; effect = "deny";}
  {action = "read"; resource = "*kubeconfig*"; effect = "deny";}
  {action = "read"; resource = "~/.ssh/*"; effect = "deny";}
  {action = "read"; resource = "~/.aws/*"; effect = "deny";}
  {action = "read"; resource = "~/.kube/*"; effect = "deny";}
  {action = "read"; resource = "~/.gnupg/*"; effect = "deny";}
  # 4b. Hard outer boundary: agenix secrets (both layers, deny before ask/allow)
  #     NOTE: external_directory checks see only "<dir>/*" (directory boundary),
  #     never the file name, so per-file exceptions cannot be expressed there.
  #     nix-secrets therefore allows the directory at layer 1 and relies on the
  #     read/edit layer below for file-level precision.
  {action = "external_directory"; resource = "/run/agenix/*"; effect = "deny";}
  {action = "read"; resource = "/run/agenix/*"; effect = "deny";}
  {action = "edit"; resource = "/run/agenix/*"; effect = "deny";}
  # 4c. nix-secrets: deny everything at the file layer first
  {action = "read"; resource = "~/nix-secrets/*"; effect = "deny";}
  {action = "edit"; resource = "~/nix-secrets/*"; effect = "deny";}
  # 3b. Trusted: only nix-secrets docs, not the secrets themselves
  #     (must stay AFTER every deny above: last match wins)
  {action = "external_directory"; resource = "~/nix-secrets/*"; effect = "allow";}
  {action = "read"; resource = "~/nix-secrets/README*"; effect = "allow";}
  # 5. Shell asks by default
  {action = "shell"; resource = "*"; effect = "ask";}
  # 6. Safe read-only commands
  {action = "shell"; resource = "git status *"; effect = "allow";}
  {action = "shell"; resource = "git diff *"; effect = "allow";}
  {action = "shell"; resource = "git log *"; effect = "allow";}
  {action = "shell"; resource = "git show *"; effect = "allow";}
  {action = "shell"; resource = "git branch *"; effect = "allow";}
  {action = "shell"; resource = "git remote *"; effect = "allow";}
  {action = "shell"; resource = "git tag *"; effect = "allow";}
  {action = "shell"; resource = "git blame *"; effect = "allow";}
  {action = "shell"; resource = "git reflog *"; effect = "allow";}
  {action = "shell"; resource = "git stash list *"; effect = "allow";}
  {action = "shell"; resource = "nix eval *"; effect = "allow";}
  {action = "shell"; resource = "nix build *"; effect = "allow";}
  {action = "shell"; resource = "nix flake *"; effect = "allow";}
  {action = "shell"; resource = "nix profile *"; effect = "allow";}
  {action = "shell"; resource = "nix store *"; effect = "allow";}
  {action = "shell"; resource = "nix search *"; effect = "allow";}
  {action = "shell"; resource = "nix doctor *"; effect = "allow";}
  {action = "shell"; resource = "darwin-rebuild build *"; effect = "allow";}
  {action = "shell"; resource = "home-manager build *"; effect = "allow";}
  {action = "shell"; resource = "nh home build *"; effect = "allow";}
  {action = "shell"; resource = "just --list *"; effect = "allow";}
  {action = "shell"; resource = "just --show *"; effect = "allow";}
  {action = "shell"; resource = "just --dry-run *"; effect = "allow";}
  {action = "shell"; resource = "statix check *"; effect = "allow";}
  {action = "shell"; resource = "deadnix *"; effect = "allow";}
  {action = "shell"; resource = "nixfmt *"; effect = "allow";}
  {action = "shell"; resource = "shellcheck *"; effect = "allow";}
  {action = "shell"; resource = "prettier --check *"; effect = "allow";}
  {action = "shell"; resource = "ruff check *"; effect = "allow";}
  {action = "shell"; resource = "rg *"; effect = "allow";}
  {action = "shell"; resource = "fd *"; effect = "allow";}
  {action = "shell"; resource = "ls *"; effect = "allow";}
  {action = "shell"; resource = "pwd"; effect = "allow";}
  {action = "shell"; resource = "date *"; effect = "allow";}
  {action = "shell"; resource = "file *"; effect = "allow";}
  {action = "shell"; resource = "stat *"; effect = "allow";}
  {action = "shell"; resource = "du *"; effect = "allow";}
  {action = "shell"; resource = "tree *"; effect = "allow";}
  {action = "shell"; resource = "bat *"; effect = "allow";}
  {action = "shell"; resource = "eza *"; effect = "allow";}
  {action = "shell"; resource = "jq *"; effect = "allow";}
  {action = "shell"; resource = "node --version *"; effect = "allow";}
  {action = "shell"; resource = "pnpm list *"; effect = "allow";}
  {action = "shell"; resource = "uv pip list *"; effect = "allow";}
  {action = "shell"; resource = "python3 --version *"; effect = "allow";}
  {action = "shell"; resource = "uname *"; effect = "allow";}
  # 7. Mutating commands still ask (rm, git push, git commit, switch)
  # 8. Hard denials
  {action = "shell"; resource = "rm -rf *"; effect = "deny";}
  {action = "shell"; resource = "git reset --hard *"; effect = "deny";}
  {action = "shell"; resource = "git push --force *"; effect = "deny";}
  {action = "shell"; resource = "cat /run/agenix/*"; effect = "deny";}
]
