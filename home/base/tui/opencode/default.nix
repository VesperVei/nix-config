# OpenCode V2 declarative configuration.
# Layered model:
#   - Global config, AGENTS.md, and shared agents are managed here.
#   - IDA MCP is global and version-pinned here.
#   - API keys come from /run/agenix/ai-cli-api-keys.zsh via {env:...} references, never literals.
#   - Runtime state (~/.local/share/opencode) is not managed by Nix.
{
  pkgs,
  ponytail,
  ...
}: let
  ponytailPlugin = pkgs.runCommand "ponytail-opencode-build-plan-only" {} ''
    cp -R ${ponytail}/. $out
    chmod -R u+w $out
    plugin="$out/.opencode/plugins/ponytail.mjs"
    needle="const addRuleset = (event) => {"
    replacement="const addRuleset = (event) => {
      if (event.agent !== 'build' && event.agent !== 'plan') return;"
    if ! grep -Fq "$needle" "$plugin"; then
      echo "Ponytail V2 addRuleset hook changed; refusing to apply agent-scope patch" >&2
      exit 1
    fi
    substituteInPlace "$plugin" --replace-fail "$needle" "$replacement"
  '';

  opencodeConfig = {
    "$schema" = "https://opencode.ai/config.json";

    # Version upgrades go through flake.lock (llm-agents opencode2), never self-update.
    update = "disable";

    # Keep the complete upstream plugin, but inject its ruleset only for the
    # built-in Build and Plan agents (patch also covers compaction).
    plugins = ["${ponytailPlugin}/.opencode/plugins"];

    mcp.servers = {
      excel = {
        type = "local";
        command = ["uvx" "excel-mcp-server" "stdio"];
        disabled = true;
      };
      burp = {
        type = "local";
        command = [
          "/Applications/Burp Suite Professional.app/Contents/Resources/jre.bundle/Contents/Home/bin/java"
          "-jar"
          "/Users/zaochuan/Documents/heck/web-sql/mcp-proxy.jar"
          "--sse-url"
          "http://127.0.0.1:9876"
        ];
        disabled = true;
      };
      firefox-devtools = {
        type = "local";
        command = [
          "npx"
          "--yes"
          "@mozilla/firefox-devtools-mcp@latest"
          "--firefoxPath"
          "/Applications/Firefox.app/Contents/MacOS/firefox"
          "--profilePath"
          "/Users/zaochuan/.config/opencode/firefox-devtools-mcp-profile"
          "--tools"
          "pages"
          "snapshot"
          "input"
          "script"
        ];
        disabled = true;
        timeout = 60000;
      };
      docx = {
        type = "local";
        command = ["/Users/zaochuan/.local/bin/docx-mcp-server"];
        disabled = true;
        timeout = 60000;
      };
      obsidian = {
        type = "local";
        command = [
          "npx"
          "-y"
          "obsidian-md-mcp"
          "--vault-path"
          "/Users/zaochuan/Documents/笔记/zaochuan"
        ];
        disabled = true;
      };
      ida = {
        type = "local";
        command = ["uvx" "--from" "ida-mcp==20261028.0.3" "ida-mcp" "stdio"];
        timeout.startup = 60000;
      };
    };

    # Permission rules live in ./permissions.nix (ordered, last match wins).
    permissions = import ./permissions.nix;

    providers = {
      openai = {
        env = ["OPENCODE_VESPER_API_KEY"];
        settings = {
          baseURL = "https://api.vespervei.com/v1";
          apiKey = "{env:OPENCODE_VESPER_API_KEY}";
          timeout = 600000;
        };
        models = {
          "gpt-5.6-luna".name = "GPT 5.6 Luna";
          "deepseek-v4.1-flash".name = "DP-v4.1-flash";
          "xem-deepseek-v4.1-flash".name = "xem/DP-v4.1-flash";
          "deepseek-v4-flash".name = "DP-v4-flash";
          "deepseek-v4-pro".name = "DP-v4-pro";
        };
      };
      xem = {
        env = ["OPENCODE_XEMGM_API_KEY"];
        package = "@opencode/ai/providers/openai-compatible";
        settings = {
          baseURL = "https://ai.xem8k5.top/v1";
          apiKey = "{env:OPENCODE_XEMGM_API_KEY}";
          timeout = 600000;
        };
        models = {
          "deepseek-v4.1-flash".name = "DP-v4.1";
          "glm-5.3".name = "glm-5.3";
        };
      };
      xem-gpt = {
        env = ["OPENCODE_XEMGPT_API_KEY"];
        package = "@opencode/ai/providers/openai-compatible";
        settings = {
          baseURL = "https://ai.xem8k5.top/v1";
          apiKey = "{env:OPENCODE_XEMGPT_API_KEY}";
          timeout = 600000;
        };
        models."gpt-5.6-sol".name = "gpt-5.6-sol";
        models."gpt-6.2-sol".name = "gpt-6.2-sol";
        models."gpt-6.2-astra".name = "gpt-6.2-astra(推理)";
      };
      xem-claude = {
        env = ["OPENCODE_XEMCLAUDE_API_KEY"];
        package = "@opencode/ai/providers/openai-compatible";
        settings = {
          baseURL = "https://ai.xem8k5.top/v1";
          apiKey = "{env:OPENCODE_XEMCLAUDE_API_KEY}";
          timeout = 600000;
        };
        models."claude-opus-4-6".name = "claude-opus-4-6";
        models."claude-sonnet-4-6".name = "claude-sonnet-4-6";
      };
      ollama = {
        package = "@opencode/ai/providers/openai-compatible";
        name = "Ollama";
        settings = {
          baseURL = "http://127.0.0.1:11434/v1";
          apiKey = "ollama";
        };
        models = {
          "qwen3:14b-opencode" = {
            name = "Qwen3 14B-8k Local";
            reasoning = true;
            tool_call = true;
          };
          "qwen3:8b-8k" = {
            name = "Qwen3 8B-8k Local";
            reasoning = true;
            tool_call = false;
          };
          "qwen3:8b-16k" = {
            name = "Qwen3 8B-16k Local";
            reasoning = true;
            tool_call = false;
          };
        };
      };
    };

    # Default model for sessions
    model = "xem/deepseek-v4.1-flash";
  };
in {
  xdg.configFile = {
    "opencode/opencode.json".text = builtins.toJSON opencodeConfig;
    "opencode/AGENTS.md".source = ../../../../agents/AGENTS.md;
    "opencode/agents/pwn.md".source = ../../../../agents/pwn.md;
  };
}
