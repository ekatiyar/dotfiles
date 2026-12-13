# vLLM in WSL

Run `vllm-serve` in one terminal to start Qwen4. Once vLLM is ready, run `lclcodex` or `lclclaude` in another. Each client reads the server's context limit at launch, which defaults to 262,144 tokens. Start a fresh client after changing that limit.

Each server start checks for the latest CUDA 13.2 nightly. Ctrl+C stops the server. Logs go to the terminal and `~/vllm-serve.log`.

Qwen4 accepts images by default and keeps the vision weights in system RAM between image requests. The GPUs handle image encoding and serve one request at a time.

The runtime (venv and caches) and reusable API key live in `~/.local/share/qwen4-vllm`. Qwen4 uses [RadixArk NVFP4](https://huggingface.co/RadixArk/Qwen4-35B-A3B-NVFP4/tree/7d83fac3c8f038eebf69d6373e332853fb5001a7) in `~/repo/models/qwen4-nvfp4`.

`lclclaude` loads both Claude MCP files. Add another with `lclclaude --mcp-config ./extra.mcp.json`.
