#!/bin/bash

# ==============================================================================
# Hardware-Aware Universal Local AI Ecosystem Setup
# ==============================================================================

# Terminal Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${BLUE}====================================================${NC}"
echo -e "${BLUE}  Universal Local AI Ecosystem Installer            ${NC}"
echo -e "${BLUE}====================================================${NC}\n"

# Interactive Hardware Profiling
echo -e "${YELLOW}Let's dimension the models for your specific hardware.${NC}"
read -p "1. What is your GPU model? (e.g., RTX 4090, RTX 5050): " GPU_NAME
read -p "2. How many GB of VRAM does the GPU have? (Numbers only, e.g., 8, 24): " GPU_VRAM
read -p "3. How many GB of system RAM do you have? (Numbers only, e.g., 32, 64): " SYS_RAM
read -p "4. What is your CPU model? (e.g., Ryzen 9 7900X, Intel Core 7): " CPU_NAME

echo -e "\n${GREEN}Analyzing profile: $GPU_NAME (${GPU_VRAM}GB VRAM) | RAM: ${SYS_RAM}GB | CPU: $CPU_NAME${NC}\n"

# VRAM-Based Model Routing Logic
if [ "$GPU_VRAM" -ge 24 ]; then
    echo -e "${CYAN}[Workstation / RTX 4090 Profile Detected]${NC} Allocating heavy-weight models (30B+)."
    MODEL_DEFAULT="qwen3.5-coder:32b"
    MODEL_ARCH="qwen3.5:32b"
    MODEL_FAST="qwen3.5-coder:14b"
elif [ "$GPU_VRAM" -ge 7 ]; then
    echo -e "${CYAN}[Performance / RTX 5050 Profile Detected]${NC} Allocating Qwen 3.5 reduced models (3B)."
    MODEL_DEFAULT="qwen3.5-coder:3b"
    MODEL_ARCH="qwen3.5:3b"
    MODEL_FAST="qwen3.5-coder:1.5b"
else
    echo -e "${CYAN}[Lightweight Profile Detected]${NC} Allocating ultra-light models to prevent offloading."
    MODEL_DEFAULT="qwen3.5-coder:1.5b"
    MODEL_ARCH="qwen3.5:0.5b"
    MODEL_FAST="qwen3.5-coder:0.5b"
fi

BIN_DIR="$HOME/.local/bin"
WRAPPER_NAME="openclaude-local"

# 1. System Dependencies
echo -e "\n${YELLOW}[1/4] Checking system environment (Ollama, NPM, Ripgrep)...${NC}"
sudo apt-get update -qq
sudo apt-get install -y curl npm nodejs ripgrep -qq

if ! command -v ollama &> /dev/null; then
    curl -fsSL https://ollama.com/install.sh | sh
fi

# 2. Optimized Model Download
echo -e "\n${YELLOW}[2/4] Synchronizing model weights for ${GPU_VRAM}GB of VRAM...${NC}"
ollama pull $MODEL_DEFAULT
ollama pull $MODEL_ARCH
ollama pull $MODEL_FAST

# 3. OpenClaude CLI Installation
echo -e "\n${YELLOW}[3/4] Installing OpenClaude CLI globally...${NC}"
sudo npm install -g @gitlawb/openclaude

# 4. Smart Wrapper Construction
echo -e "\n${YELLOW}[4/4] Generating dynamic engine selector...${NC}"
mkdir -p "$BIN_DIR"

cat <<EOF > "$BIN_DIR/$WRAPPER_NAME"
#!/bin/bash

SELECTED_MODEL="$MODEL_DEFAULT"

if [ "\$1" == "arch" ]; then
    SELECTED_MODEL="$MODEL_ARCH"
    shift
elif [ "\$1" == "code" ]; then
    SELECTED_MODEL="$MODEL_DEFAULT"
    shift
elif [ "\$1" == "fast" ]; then
    SELECTED_MODEL="$MODEL_FAST"
    shift
elif [ "\$1" == "help" ]; then
    echo -e "Usage: openclaude-local [model] [arguments]"
    echo -e "\nModels configured for your VRAM (${GPU_VRAM}GB):"
    echo -e "  code : \$MODEL_DEFAULT (Default - Refactoring and pure code syntax)"
    echo -e "  arch : \$MODEL_ARCH (Architecture, massive context, and deep reasoning)"
    echo -e "  fast : \$MODEL_FAST (Instant execution for short scripts and trivial tasks)"
    exit 0
fi

export CLAUDE_CODE_USE_OPENAI=1
export OPENAI_BASE_URL="http://localhost:11434/v1"
export OPENAI_MODEL="\$SELECTED_MODEL"

echo -e "\033[0;32m[System]\033[0m Starting OpenClaude with: \033[1;33m\$OPENAI_MODEL\033[0m"
exec openclaude "\$@"
EOF

chmod +x "$BIN_DIR/$WRAPPER_NAME"

# Path Validation
if [[ ":$PATH:" != *":$BIN_DIR:"* ]]; then
    echo "export PATH=\"\$PATH:$BIN_DIR\"" >> "$HOME/.bashrc"
    export PATH="$PATH:$BIN_DIR"
fi

echo -e "\n${GREEN}==============================================================================${NC}"
echo -e "${GREEN}Setup Successfully Completed for: $GPU_NAME!${NC}"
echo -e "The CLI is now mapped to the mathematically optimal models for this machine."
echo -e "\nAvailable commands:"
echo -e "  ${BLUE}openclaude-local${NC}        -> Runs $MODEL_DEFAULT"
echo -e "  ${BLUE}openclaude-local arch${NC}   -> Runs $MODEL_ARCH"
echo -e "  ${BLUE}openclaude-local fast${NC}   -> Runs $MODEL_FAST"
echo -e "==============================================================================\n"
