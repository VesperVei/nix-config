{
  pkgs,
  llm-agents,
  ...
}: {
  home.packages = with pkgs;
    [
      mitmproxy # http/https proxy tool
      wireshark # network analyzer
      ollama # local model runner for offline use
    ]
    # AI Agent Tools
    ++ (with llm-agents.packages.${pkgs.stdenv.hostPlatform.system}; [
      # Agents
      codex
      # cursor-cli
      # claude-code
      opencode2

      # Utilities
      rtk # CLI proxy that reduces LLM token consumption
    ]);
}
