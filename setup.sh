#!/bin/bash
# ╔══════════════════════════════════════════════╗
# ║   Pentest Agent — Setup Script              ║
# ║   Installa Ollama + modello consigliato     ║
# ╚══════════════════════════════════════════════╝

set -e

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; RESET='\033[0m'

echo -e "${RED}${BOLD}"
echo "  ╔═══════════════════════════════════════╗"
echo "  ║   AUTONOMOUS PENTEST AGENT — SETUP   ║"
echo "  ╚═══════════════════════════════════════╝"
echo -e "${RESET}"

# ── 1. Python deps ──────────────────────────────
echo -e "${CYAN}[1/4] Installing Python dependencies...${RESET}"
pip install ollama rich --break-system-packages -q
echo -e "${GREEN}✓ ollama, rich installed${RESET}"

# ── 2. System tools ─────────────────────────────
echo -e "${CYAN}[2/4] Installing nmap...${RESET}"
if command -v apt-get &>/dev/null; then
    sudo apt-get install -y nmap dnsutils -q
elif command -v brew &>/dev/null; then
    brew install nmap
elif command -v pacman &>/dev/null; then
    sudo pacman -S nmap bind --noconfirm
else
    echo -e "${YELLOW}⚠ Install nmap manually for your OS${RESET}"
fi
echo -e "${GREEN}✓ nmap ready${RESET}"

# ── 3. Ollama ───────────────────────────────────
echo -e "${CYAN}[3/4] Installing Ollama...${RESET}"
if command -v ollama &>/dev/null; then
    echo -e "${GREEN}✓ Ollama already installed$(ollama --version)${RESET}"
else
    curl -fsSL https://ollama.com/install.sh | sh
    echo -e "${GREEN}✓ Ollama installed${RESET}"
fi

# ── 4. Model selection ──────────────────────────
echo -e "${CYAN}[4/4] Model selection${RESET}"
echo ""
echo -e "${BOLD}Available models (ranked by tool-use ability):${RESET}"
echo ""
echo -e "  ${GREEN}[1]${RESET} qwen2.5:7b     4.7GB  ★★★★★  ${BOLD}RECOMMENDED${RESET} — best tool use, 8GB RAM"
echo -e "  ${GREEN}[2]${RESET} qwen2.5:14b    9.0GB  ★★★★★  Better reasoning, needs 16GB RAM"
echo -e "  ${GREEN}[3]${RESET} llama3.1:8b    4.9GB  ★★★★   Meta's model, solid tool use"
echo -e "  ${GREEN}[4]${RESET} mistral-nemo   7.1GB  ★★★★   Good balance speed/quality"
echo -e "  ${GREEN}[5]${RESET} deepseek-r1:8b 5.0GB  ★★★★   Reasoning model, verbose"
echo -e "  ${GREEN}[6]${RESET} phi4:14b       9.0GB  ★★★★   Microsoft, strong reasoning"
echo ""
read -p "$(echo -e ${BOLD})Choose model [1-6, default=1]: $(echo -e ${RESET})" choice

case "$choice" in
    2) MODEL="qwen2.5:14b" ;;
    3) MODEL="llama3.1:8b" ;;
    4) MODEL="mistral-nemo:12b" ;;
    5) MODEL="deepseek-r1:8b" ;;
    6) MODEL="phi4:14b" ;;
    *) MODEL="qwen2.5:7b" ;;
esac

echo -e "${CYAN}Pulling ${MODEL}...${RESET}"
ollama pull "$MODEL"
echo -e "${GREEN}✓ ${MODEL} ready${RESET}"

# ── Done ────────────────────────────────────────
echo ""
echo -e "${GREEN}${BOLD}╔══════════════════════════════════╗${RESET}"
echo -e "${GREEN}${BOLD}║  Setup complete! How to run:     ║${RESET}"
echo -e "${GREEN}${BOLD}╚══════════════════════════════════╝${RESET}"
echo ""
echo -e "  ${BOLD}1. Start Ollama (separate terminal):${RESET}"
echo -e "     ${CYAN}ollama serve${RESET}"
echo ""
echo -e "  ${BOLD}2. Run the agent:${RESET}"
echo -e "     ${CYAN}python pentest_agent_local.py scanme.nmap.org${RESET}"
echo -e "     ${CYAN}python pentest_agent_local.py 192.168.1.1 ${MODEL}${RESET}"
echo ""
echo -e "  ${BOLD}Safe demo target:${RESET} scanme.nmap.org (official Nmap test server)"
echo ""
