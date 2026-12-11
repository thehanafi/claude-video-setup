#!/usr/bin/env bash
# =============================================================================
#  Claude Video Workshop — one-command setup for macOS (and Linux)
#
#  Run in Terminal:
#    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/thehanafi/claude-video-setup/main/install.sh)"
#
#  Installs: Homebrew (Mac), Git + Git LFS, Node.js 22+, FFmpeg, Python 3,
#  yt-dlp, Claude Code, Hyperframes (+ its Chrome), the Hyperframes and
#  Remotion skills for Claude, and the workshop folder in your home folder.
#  Safe to run again: anything already installed is skipped.
# =============================================================================

# Written for the bash 3.2 that ships with macOS: no associative arrays.
set -uo pipefail

REPO_SLUG="thehanafi/claude-video-setup"
REPO_URL="https://github.com/${REPO_SLUG}.git"
RAW_URL="https://raw.githubusercontent.com/${REPO_SLUG}/main"
WORKSHOP_DIR="$HOME/claude-video-workshop"
LOG_FILE="$HOME/claude-video-workshop-install.log"
MIN_NODE=22

# ---------------------------------------------------------------- output ----
if [ -t 1 ]; then
  BOLD=$'\033[1m'; GREEN=$'\033[32m'; YELLOW=$'\033[33m'; RED=$'\033[31m'; BLUE=$'\033[34m'; RESET=$'\033[0m'
else
  BOLD=""; GREEN=""; YELLOW=""; RED=""; BLUE=""; RESET=""
fi
FAILED=""

step() { printf '\n%s==> %s%s\n' "$BLUE$BOLD" "$1" "$RESET"; }
ok()   { printf '%s  ✓ %s%s\n' "$GREEN" "$1" "$RESET"; }
warn() { printf '%s  ! %s%s\n' "$YELLOW" "$1" "$RESET"; }
fail() { printf '%s  ✗ %s%s\n' "$RED" "$1" "$RESET"; FAILED="${FAILED}  - $1"$'\n'; }
have() { command -v "$1" >/dev/null 2>&1; }

# Keep a copy of everything in a log file for troubleshooting in class.
: > "$LOG_FILE" 2>/dev/null || LOG_FILE="/tmp/claude-video-workshop-install.log"
exec > >(tee -a "$LOG_FILE") 2>&1

node_major() { node -v 2>/dev/null | sed -E 's/^v([0-9]+).*/\1/'; }

# Can we ask for a password here? (No, when Claude runs this script for you.)
can_prompt() { ( : < /dev/tty ) 2>/dev/null; }

# Add a line to a shell startup file once.
add_line() {
  local file="$1" line="$2"
  touch "$file"
  grep -qsF "$line" "$file" || printf '\n%s\n' "$line" >> "$file"
}

need_sudo() {
  if sudo -n true 2>/dev/null; then return 0; fi
  if ! can_prompt; then
    printf '\n%sThis step needs your computer password, which can only be typed in Terminal.%s\n' "$YELLOW$BOLD" "$RESET"
    printf 'Open the Terminal app, paste this line, press Enter, and type your password when asked:\n\n'
    printf '  /bin/bash -c "$(curl -fsSL %s/install.sh)"\n\n' "$RAW_URL"
    exit 2
  fi
  printf '%s  Your computer password is needed once (nothing shows while you type — that is normal).%s\n' "$YELLOW" "$RESET"
  sudo -v < /dev/tty || { fail "Password not accepted"; exit 1; }
  # Keep the password fresh until the script ends.
  ( while true; do sudo -n true 2>/dev/null; sleep 50; kill -0 "$$" 2>/dev/null || exit; done ) &
}

# -------------------------------------------------------------- welcome -----
printf '%s\n  Claude Video Workshop setup%s\n' "$BOLD" "$RESET"
printf '  This takes about 10–20 minutes. Keep this window open until it says DONE.\n'
printf '  Log: %s\n' "$LOG_FILE"

OS="$(uname -s)"
case "$OS" in
  Darwin) PLATFORM=mac ;;
  Linux)  PLATFORM=linux ;;
  *) printf 'This script is for Mac or Linux. On Windows, use install.ps1 (see the README).\n'; exit 1 ;;
esac

# ===================================================================== MAC ===
install_mac() {
  local macver major
  macver="$(sw_vers -productVersion 2>/dev/null || echo 0)"
  major="${macver%%.*}"
  if [ "${major:-0}" -lt 13 ]; then
    fail "macOS $macver is too old for Claude Code (needs macOS 13 or newer). Update macOS first."
    return
  elif [ "${major:-0}" -lt 15 ]; then
    warn "macOS $macver: everything installs, but Remotion needs macOS 15 (Sequoia) or newer. Hyperframes works fine."
  fi

  step "Homebrew (installs the other tools)"
  if ! have brew; then
    for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
      [ -x "$b" ] && eval "$("$b" shellenv)" && break
    done
  fi
  if have brew; then
    ok "Homebrew already installed"
  else
    need_sudo
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" < /dev/null
    for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
      [ -x "$b" ] && eval "$("$b" shellenv)" && break
    done
    if have brew; then ok "Homebrew installed"; else fail "Homebrew did not install"; return; fi
  fi
  # Make brew available in every new Terminal window.
  local brewbin; brewbin="$(command -v brew)"
  add_line "$HOME/.zprofile" "eval \"\$($brewbin shellenv)\""
  add_line "$HOME/.bash_profile" "eval \"\$($brewbin shellenv)\""
  export HOMEBREW_NO_ENV_HINTS=1 HOMEBREW_NO_INSTALL_CLEANUP=1

  brew_get() { # formula, label, command-to-check
    if have "$3"; then ok "$2 already installed"; return; fi
    printf '  Installing %s…\n' "$2"
    if brew install "$1" < /dev/null && have "$3"; then ok "$2 installed"; else fail "$2 did not install (try: brew install $1)"; fi
  }

  step "Git"
  brew_get git "Git" git
  brew_get git-lfs "Git LFS" git-lfs

  step "Node.js ${MIN_NODE}+"
  if have node && [ "$(node_major)" -ge "$MIN_NODE" ]; then
    ok "Node.js $(node -v) already installed"
  else
    have node && warn "Node.js $(node -v) is too old; installing a newer one with Homebrew"
    brew install node < /dev/null || brew upgrade node < /dev/null
    hash -r
    if have node && [ "$(node_major)" -ge "$MIN_NODE" ]; then
      ok "Node.js $(node -v) installed"
    else
      fail "Node.js ${MIN_NODE}+ is not the active version. If you use nvm, run: nvm install 22 && nvm alias default 22"
    fi
  fi

  step "FFmpeg (video engine)"
  brew_get ffmpeg "FFmpeg" ffmpeg

  step "Python 3"
  if have python3 && python3 -c 'import sys' >/dev/null 2>&1; then ok "Python 3 already installed"
  else brew_get python "Python 3" python3; fi

  step "yt-dlp (video downloader)"
  brew_get yt-dlp "yt-dlp" yt-dlp
}

# =================================================================== LINUX ===
install_linux() {
  if ! have apt-get; then
    fail "Only Ubuntu/Debian (apt) is supported on Linux. Install git, git-lfs, Node.js 22+, ffmpeg, python3 and yt-dlp yourself, then re-run."
    return
  fi
  need_sudo
  step "System packages (Git, Git LFS, FFmpeg, Python, unzip)"
  if sudo apt-get update -y < /dev/null && \
     sudo DEBIAN_FRONTEND=noninteractive apt-get install -y git git-lfs ffmpeg python3 curl unzip ca-certificates < /dev/null; then
    ok "System packages installed"
  else
    fail "apt-get could not install the system packages"
  fi

  step "Node.js ${MIN_NODE}+"
  if have node && [ "$(node_major)" -ge "$MIN_NODE" ]; then
    ok "Node.js $(node -v) already installed"
  else
    curl -fsSL https://deb.nodesource.com/setup_22.x -o /tmp/nodesource_setup.sh && \
      sudo -E bash /tmp/nodesource_setup.sh < /dev/null && \
      sudo apt-get install -y nodejs < /dev/null
    hash -r
    if have node && [ "$(node_major)" -ge "$MIN_NODE" ]; then ok "Node.js $(node -v) installed"
    else fail "Node.js ${MIN_NODE}+ did not install"; fi
  fi

  step "yt-dlp (video downloader)"
  mkdir -p "$HOME/.local/bin"
  if curl -fsSL https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp -o "$HOME/.local/bin/yt-dlp" && \
     chmod +x "$HOME/.local/bin/yt-dlp"; then
    ok "yt-dlp installed"
  else
    fail "yt-dlp did not download"
  fi
}

# ================================================================ BOTH ======
install_common() {
  export PATH="$HOME/.local/bin:$PATH"
  for f in "$HOME/.zshrc" "$HOME/.bashrc"; do
    add_line "$f" 'export PATH="$HOME/.local/bin:$PATH"'
  done

  have git-lfs && git lfs install --skip-repo >/dev/null 2>&1

  step "Claude Code"
  if have claude; then
    ok "Claude Code already installed ($(claude --version 2>/dev/null | head -1))"
  else
    bash -c "$(curl -fsSL https://claude.ai/install.sh)" < /dev/null
    hash -r
    if have claude; then ok "Claude Code installed"; else fail "Claude Code did not install (see https://code.claude.com/docs/en/troubleshoot-install)"; fi
  fi

  if ! have npm || [ "$(node_major)" -lt "$MIN_NODE" ] 2>/dev/null; then
    fail "Skipping Hyperframes and skills because Node.js ${MIN_NODE}+ is missing"
    return
  fi

  step "Hyperframes (HTML-to-video renderer)"
  local npm_g_dir; npm_g_dir="$(npm prefix -g 2>/dev/null)"
  if [ -w "$npm_g_dir/lib" ] || [ -w "$npm_g_dir" ]; then
    npm install -g hyperframes@latest < /dev/null
  else
    sudo npm install -g hyperframes@latest < /dev/null
  fi
  hash -r
  if have hyperframes; then
    ok "Hyperframes $(hyperframes --version 2>/dev/null | head -1) installed"
    printf '  Downloading the Chrome that Hyperframes renders with…\n'
    if hyperframes browser ensure < /dev/null; then ok "Render browser ready"; else warn "Chrome download failed; it will retry on the first render"; fi
  else
    fail "Hyperframes did not install (try: npm install -g hyperframes)"
  fi

  step "Video skills for Claude (Hyperframes + Remotion)"
  if npx -y skills@latest add heygen-com/hyperframes -g -a claude-code -s '*' -y < /dev/null; then
    ok "Hyperframes skills added"
  else
    fail "Hyperframes skills did not install (try: npx skills add heygen-com/hyperframes)"
  fi
  if npx -y skills@latest add remotion-dev/skills -g -a claude-code -s '*' -y < /dev/null; then
    ok "Remotion skills added"
  else
    fail "Remotion skills did not install (try: npx skills add remotion-dev/skills)"
  fi

  step "Workshop folder"
  if [ -d "$WORKSHOP_DIR/.git" ]; then
    git -C "$WORKSHOP_DIR" pull --ff-only < /dev/null && ok "Workshop folder updated: $WORKSHOP_DIR" \
      || warn "Could not update $WORKSHOP_DIR (your own files are untouched)"
  elif [ -e "$WORKSHOP_DIR" ]; then
    warn "$WORKSHOP_DIR already exists and is not from this repo; leaving it alone"
  else
    if git clone --depth 1 "$REPO_URL" "$WORKSHOP_DIR" < /dev/null; then ok "Workshop folder created: $WORKSHOP_DIR"
    else fail "Could not download the workshop folder"; fi
  fi
  chmod +x "$WORKSHOP_DIR"/*.sh 2>/dev/null
}

# ================================================================== RUN =====
if [ "$PLATFORM" = mac ]; then install_mac; else install_linux; fi
install_common

step "Final check"
if [ -x "$WORKSHOP_DIR/check.sh" ]; then
  "$WORKSHOP_DIR/check.sh"
fi

printf '\n'
if [ -z "$FAILED" ]; then
  printf '%s  DONE — everything is installed.%s\n\n' "$GREEN$BOLD" "$RESET"
else
  printf '%s  Finished, but these steps had problems:%s\n%s\n' "$YELLOW$BOLD" "$RESET" "$FAILED"
  printf '  Run the same command again, or show this window to the trainer.\n'
  printf '  Log file: %s\n\n' "$LOG_FILE"
fi
printf '%sNext:%s close this window, open a NEW Terminal window, then type:\n\n' "$BOLD" "$RESET"
printf '    cd ~/claude-video-workshop\n    claude\n\n'
printf 'The first time, Claude asks you to log in with your Claude account (Pro plan or higher).\n'
[ -z "$FAILED" ]
