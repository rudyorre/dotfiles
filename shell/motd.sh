#!/usr/bin/env bash
# shell/motd.sh - Minimal SSH startup banner (Two-Tone Shadow R · Matcha/Phosphor)

set -u

# 24-bit TrueColor ANSI helpers (Matcha / Phosphor palette)
R1='\033[38;2;137;232;211m' # bright mint
R2='\033[38;2;115;218;202m' # mint
R3='\033[38;2;140;217;154m' # light matcha
R4='\033[38;2;158;206;106m' # matcha green
R5='\033[38;2;126;201;138m' # sage
R6='\033[38;2;91;184;165m'  # seafoam
R7='\033[38;2;65;166;181m'  # muted teal

SH='\033[38;2;59;110;104m'  # deep forest-teal shadow/bevel
KEY='\033[38;2;91;184;165m'  # stat label
VAL='\033[38;2;192;202;245m' # stat value
DIM='\033[38;2;86;95;137m'   # muted separator/punctuation
BOLD='\033[1m'
RST='\033[0m'

# --- Gather live system stats (Linux + macOS) ---
USER_NAME="${USER:-$(whoami)}"
HOST_NAME="$(hostname -s 2>/dev/null || hostname)"

if [ "$(uname -s)" = "Darwin" ]; then
  OS_INFO="macOS $(sw_vers -productVersion 2>/dev/null || echo '')"
  UP_INFO="$(uptime | sed -E 's/^.*up +([^,]+),.*$/\1/' | tr -s ' ')"
  MEM_INFO="$(vm_stat 2>/dev/null | awk '/Pages active/ {a=$3} END {printf "~%.1fG active", a*4096/1073741824}')"
  DISK_INFO="$(df -h / | awk 'NR==2 {printf "%s / %s (%s)", $3, $2, $5}')"
else
  if [ -r /etc/os-release ]; then
    OS_INFO="$(. /etc/os-release && printf '%s' "${PRETTY_NAME:-Linux}")"
  else
    OS_INFO="$(uname -sr)"
  fi
  UP_INFO="$(uptime -p 2>/dev/null | sed 's/^up //; s/ hours\?/h/g; s/ minutes\?/m/g; s/ days\?/d/g; s/,//g')"
  [ -z "$UP_INFO" ] && UP_INFO="just booted"
  MEM_INFO="$(free -h 2>/dev/null | awk '/^Mem:/ {printf "%s / %s", $3, $2}')"
  DISK_INFO="$(df -h / 2>/dev/null | awk 'NR==2 {printf "%s / %s (%s)", $3, $2, $5}')"
fi

if command -v tmux >/dev/null 2>&1; then
  TMUX_COUNT="$(tmux list-sessions 2>/dev/null | wc -l | tr -d ' ')"
  if [ "${TMUX_COUNT:-0}" -gt 1 ]; then
    TMUX_INFO="${TMUX_COUNT} sessions"
  elif [ "${TMUX_COUNT:-0}" -eq 1 ]; then
    TMUX_INFO="1 session"
  else
    TMUX_INFO="none"
  fi
else
  TMUX_INFO="not installed"
fi

# --- Render Two-Tone Shadow R + stats ---
printf '\n'
printf "   ${R1}███████${SH}╗${RST}     ${BOLD}${R1}%s${DIM}@${R4}%s${RST}\n" "$USER_NAME" "$HOST_NAME"
printf "   ${R2}██${SH}╔═══${R2}██${SH}╗${RST}    ${DIM}───────────────────────${RST}\n"
printf "   ${R3}██${SH}║   ${R3}██${SH}║${RST}    ${KEY}%-6s${RST} ${VAL}%s${RST}\n" "os" "$OS_INFO"
printf "   ${R4}███████${SH}╔╝${RST}    ${KEY}%-6s${RST} ${VAL}%s${RST}\n" "up" "$UP_INFO"
printf "   ${R5}██${SH}╔══${R5}██${SH}╗${RST}     ${KEY}%-6s${RST} ${VAL}%s${RST}\n" "mem" "$MEM_INFO"
printf "   ${R6}██${SH}║  ${SH}╚${R6}██${SH}╗${RST}    ${KEY}%-6s${RST} ${VAL}%s${RST}\n" "disk" "$DISK_INFO"
printf "   ${SH}╚═╝   ╚═╝${RST}    ${KEY}%-6s${RST} ${VAL}%s${RST}\n" "tmux" "$TMUX_INFO"
printf '\n'
