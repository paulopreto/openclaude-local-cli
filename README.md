# OpenClaude Local CLI

A hardware-aware, universal installation script for deploying local LLMs specifically optimized for NVIDIA RTX 5050 and RTX 4090 GPUs. This tool dynamically allocates optimal model weights based on your VRAM out of the box, building around the robust `@gitlawb/openclaude` NPM ecosystem.

## Features

- 🧠 **Hardware Auto-Profiling:** Detects your RAM, CPU, and VRAM layout.
- 🚀 **Dynamic Model Routing:** Downloads and serves the most optimal model variant for your GPU (`7B` vs `14B` vs `32B`).
- ⚡ **Zero-Config Dependencies:** Installs `npm`, `nodejs`, `ripgrep`, and `ollama` seamlessly on Debian/Ubuntu systems.
- 🛠️ **Semantic Command Interface:** Mapped shortcuts (`code`, `arch`, `fast`) for different model usage intents.

## Installation

You can install and configure the CLI directly in a single step using the `curl | bash` string.

### One-Line Setup (Recommended)
```bash
curl -fsSL https://raw.githubusercontent.com/YourUsername/openclaude-local-cli/main/install.sh | bash
```

*(Alternatively, you can clone the repository and run `./install.sh`)*

## Hardware Support & Model Matrix

During setup, you will be asked to confirm your hardware specifications. Based on **VRAM**, the `.sh` script installs the following configuration of models:

| Profile | VRAM | Default (`code`) | Architecture (`arch`) | Fast Execution (`fast`) |
|----------|-------|------------------|-----------------------|-------------------------|
| **SOTA (RTX 4090)** | ≥ 24GB| Qwen 3.5 Coder 32B | Qwen 3.5 32B | Qwen 3.5 Coder 14B |
| **Perf (RTX 5050)** | ≥ 7GB | Qwen 3.5 Coder 3B | Qwen 3.5 3B | Qwen 3.5 Coder 1.5B |
| **Lightweight** | < 7GB | Qwen 3.5 Coder 1.5B | Qwen 3.5 0.5B | Qwen 3.5 Coder 0.5B |

## Usage

Once installed, your bash profile (`$PATH`) will have a new smart wrapper: `openclaude-local`.

```bash
# Run with the Default Model (Code-focused)
openclaude-local

# Run with the Architecture Model (Deep context/reasoning)
openclaude-local arch

# Run with the Fast Model (Quick automation/scripts)
openclaude-local fast
```

## License
MIT License
