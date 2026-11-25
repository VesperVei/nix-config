# agents

Reusable, symlink-first agent resources shared across AI CLI tools.

This directory is the canonical source for baseline agent rules and supporting command references.
The primary workflow is to symlink files from here into each agent runtime/config location.

## What this directory contains

- `AGENTS.md`: global baseline rules for coding agents.
- `permissions.md`: permission policies for agent tool access.
- `install-rules.py`: installs the baseline by creating symlinks in supported agent config dirs.
- `install-cli.md`: curated CLI install/update command snippets.
- `install-skills.md`: curated `npx skills` command snippets.
- `opencode-permission-tmpl.json`: reference permission template for OpenCode.

## Core workflow

1. Maintain shared rules in `agents/AGENTS.md`.
2. Define permission policies in `agents/permissions.md`.
3. Run `install-rules.py` to refresh symlinks in local agent homes.
4. Use `install-cli.md` and `install-skills.md` as reference snippets when needed.

## Install baseline rules

Run from the repository root:

```bash
python3 agents/install-rules.py
```

Current targets:

- Codex: `AGENTS.md` -> `${CODEX_HOME:-~/.codex}/AGENTS.md`
- Claude Code: `AGENTS.md` -> `~/.claude/CLAUDE.md`

OpenCode is no longer managed here: its `AGENTS.md`, agents, and global config are installed by Home Manager (`home/base/tui/opencode/default.nix`).

Behavior:

- Each target is handled independently.
- Missing destination directories are skipped.
- Existing destination file/symlink is replaced with a symlink to this repo source file.

## About snippets

Use `install-cli.md` and `install-skills.md` as snippet libraries:

- review the commands
- select what you need
- run selected commands manually

## Conventions

- Keep files portable and reviewable.
- Keep secrets and machine-specific credentials out of this directory.
- Keep guidance generic enough to reuse across multiple agent environments.
- Do not manage API keys, provider tokens, or MCP tokens in tracked files.

## Goal

Maintain one reusable source of truth for agent setup that stays simple to sync and easy to evolve.
