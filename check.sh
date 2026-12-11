#!/usr/bin/env bash
# Checks that everything the workshop needs is installed. Run: ./check.sh
export PATH="$HOME/.local/bin:$PATH"
for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  [ -x "$b" ] && eval "$("$b" shellenv)" && break
done

if [ -t 1 ]; then G=$'\033[32m'; R=$'\033[31m'; B=$'\033[1m'; X=$'\033[0m'; else G=""; R=""; B=""; X=""; fi
missing=0

check() { # label, command, version-args, fix
  if command -v "$2" >/dev/null 2>&1; then
    printf '%s  ✓ %-14s%s %s\n' "$G" "$1" "$X" "$("$2" $3 2>&1 | head -1 | cut -c1-60)"
  else
    printf '%s  ✗ %-14s%s missing — %s\n' "$R" "$1" "$X" "$4"; missing=$((missing + 1))
  fi
}

printf '%sWorkshop setup check%s\n' "$B" "$X"
check "Claude Code" claude      "--version" "re-run the install command"
check "Git"         git         "--version" "re-run the install command"
check "Node.js"     node        "-v"        "re-run the install command"
check "FFmpeg"      ffmpeg      "-version"  "re-run the install command"
check "FFprobe"     ffprobe     "-version"  "comes with FFmpeg"
check "Python 3"    python3     "--version" "re-run the install command"
check "yt-dlp"      yt-dlp      "--version" "re-run the install command"
check "Hyperframes" hyperframes "--version" "npm install -g hyperframes"

if command -v node >/dev/null 2>&1; then
  major="$(node -v | sed -E 's/^v([0-9]+).*/\1/')"
  if [ "$major" -lt 22 ]; then
    printf '%s  ✗ Node.js is v%s; Hyperframes needs v22 or newer%s\n' "$R" "$major" "$X"; missing=$((missing + 1))
  fi
fi

for s in hyperframes remotion-best-practices; do
  if [ -d "$HOME/.claude/skills/$s" ]; then
    printf '%s  ✓ %-14s%s installed\n' "$G" "skill: ${s%%-*}" "$X"
  else
    printf '%s  ✗ %-14s%s missing — re-run the install command\n' "$R" "skill: ${s%%-*}" "$X"; missing=$((missing + 1))
  fi
done

if [ "$missing" -eq 0 ]; then
  printf '%s  All set.%s\n' "$G$B" "$X"
else
  printf '%s  %d item(s) missing.%s\n' "$R$B" "$missing" "$X"
fi
[ "$missing" -eq 0 ]
