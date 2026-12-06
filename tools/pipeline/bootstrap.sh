#!/usr/bin/env bash
# Foreman bootstrap — idempotent. Safe to run at the top of every pipeline
# invocation; installs only what is missing. Nothing here touches the user's
# game folders.
set -euo pipefail
ROJO_VERSION="7.7.0"
mkdir -p "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"

if ! command -v rojo >/dev/null 2>&1 && [ ! -x "$HOME/.local/bin/rojo" ]; then
  echo "[bootstrap] installing rojo ${ROJO_VERSION}"
  case "$(uname -m)" in
    x86_64) A=x86_64 ;;
    aarch64|arm64) A=aarch64 ;;
    *) echo "[bootstrap] unsupported arch $(uname -m)" >&2; exit 1 ;;
  esac
  tmp=$(mktemp -d)
  curl -sL --max-time 90 -o "$tmp/rojo.zip" \
    "https://github.com/rojo-rbx/rojo/releases/download/v${ROJO_VERSION}/rojo-${ROJO_VERSION}-linux-${A}.zip"
  unzip -o -q "$tmp/rojo.zip" -d "$HOME/.local/bin/"
  chmod +x "$HOME/.local/bin/rojo"
fi


install_tool() { # name, url (zip containing the binary)
  local name="$1" url="$2"
  if [ -x "$HOME/.local/bin/$name" ]; then return 0; fi
  echo "[bootstrap] installing $name"
  local tmp; tmp=$(mktemp -d)
  curl -sL --max-time 90 -o "$tmp/$name.zip" "$url"
  unzip -o -q "$tmp/$name.zip" -d "$HOME/.local/bin/"
  chmod +x "$HOME/.local/bin/$name"
}
install_tool selene "https://github.com/Kampfkarren/selene/releases/download/0.29.0/selene-0.29.0-linux.zip"
STYLUA_VER=$(curl -s --max-time 20 https://api.github.com/repos/JohnnyMorganz/StyLua/releases/latest | grep -oP '"tag_name":\s*"\K[^"]+' || echo v2.5.2)
install_tool stylua "https://github.com/JohnnyMorganz/StyLua/releases/download/${STYLUA_VER}/stylua-linux-x86_64.zip"

echo "[bootstrap] selene $("$HOME/.local/bin/selene" --version 2>/dev/null || echo MISSING)"
echo "[bootstrap] stylua $("$HOME/.local/bin/stylua" --version 2>/dev/null || echo MISSING)"

echo "[bootstrap] rojo   $("$HOME/.local/bin/rojo" --version 2>/dev/null || rojo --version)"
echo "[bootstrap] node   $(node --version)"
echo "[bootstrap] ready"
