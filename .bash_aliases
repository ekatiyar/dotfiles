alias cd="z"
alias cdi="zi"

#Navigation
alias ll="ls -lah"

# Claude Code
alias claude='claude --mcp-config "$HOME/.claude/.mcp.json"'
alias fable='claude --model fable'
alias sonnet='claude --model sonnet'
alias rclaude='claude --settings '"'"'{"env": {"DISABLE_TELEMETRY": ""}}'"'"''

# Codex
alias luna='codex --model gpt-5.6-luna'
alias astra='codex --model gpt-6.3-astra -c model_reasoning_effort=medium -c plan_mode_reasoning_effort=medium'
alias terra='codex --model gpt-6.1-terra'

# Local LLMs
alias lclclaude='_vllm_window=$(_vllm_context_window) &&
    ANTHROPIC_AUTH_TOKEN="$(<"${XDG_DATA_HOME:-$HOME/.local/share}/qwen4-vllm/api-key")" \
    CLAUDE_CODE_MAX_CONTEXT_TOKENS="$_vllm_window" CLAUDE_CODE_AUTO_COMPACT_WINDOW="$_vllm_window" \
    env -u ANTHROPIC_API_KEY claude --model local-vllm --effort high \
        --settings "$HOME/.config/vllm/claude.json" \
        --mcp-config "$HOME/.claude/.mcp.json" "$HOME/.claude/lclclaude.mcp.json" \
        --exclude-dynamic-system-prompt-sections'
alias lclcodex='_vllm_window=$(_vllm_context_window) &&
    QWEN4_VLLM_API_KEY="$(<"${XDG_DATA_HOME:-$HOME/.local/share}/qwen4-vllm/api-key")" \
    codex --profile vllm -c "model_context_window=$_vllm_window" \
        -c "model_auto_compact_token_limit=$((_vllm_window * 9 / 10))"'
