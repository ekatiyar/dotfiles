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
