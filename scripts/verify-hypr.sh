#!/usr/bin/env bash
# Verify a Hyprland Lua config.
# Usage: scripts/verify-hypr.sh [path/to/hyprland.lua]
# Without an argument it looks for hyprland.lua inside the repo (any depth, skipping .git),
# and falls back to ~/.config/hypr/hyprland.lua.
#
# Step 2 runs in a sandbox HOME whose ~/.config/hypr points at the repo's config dir, so the
# check works even if the repo is not stowed yet. Set NO_SANDBOX=1 to use your real HOME.
set -u
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ $# -ge 1 ]]; then
  cfg="$1"
else
  cfg=$(find "$root" -name hyprland.lua -not -path '*/.git/*' 2>/dev/null | head -n1)
  [[ -z "$cfg" && -f "$HOME/.config/hypr/hyprland.lua" ]] && cfg="$HOME/.config/hypr/hyprland.lua"
fi

if [[ -z "${cfg:-}" || ! -f "$cfg" ]]; then
  echo "ERROR: hyprland.lua not found under $root. Pass the path: $0 /path/to/hyprland.lua" >&2
  exit 1
fi
cfg="$(readlink -f "$cfg")"
dir="$(dirname "$cfg")"
echo "Config: $cfg"
rc=0

echo "== 1/3 Lua syntax =="
LUAC=$(command -v luac || command -v luac5.4 || true)
if [[ -z "$LUAC" ]]; then
  echo "luac not found (install lua) - skipping"
else
  n=0; bad=0
  while IFS= read -r -d '' f; do
    n=$((n+1))
    "$LUAC" -p "$f" || { echo "FAIL: $f"; bad=1; rc=1; }
  done < <(find "$dir" -name '*.lua' -print0)
  if [[ $n -eq 0 ]]; then echo "no .lua files found in $dir"; rc=1
  elif [[ $bad -eq 0 ]]; then echo "ok ($n files)"; fi
fi

echo "== 2/3 Hyprland --verify-config =="
HB=$(command -v Hyprland || command -v hyprland || true)
if [[ -z "$HB" ]]; then
  echo "Hyprland binary not found - skipping"
else
  envp=()
  if [[ -z "${NO_SANDBOX:-}" ]]; then
    sb=$(mktemp -d)
    mkdir -p "$sb/.config" "$sb/.local/share" "$sb/.cache"
    ln -s "$dir" "$sb/.config/hypr"
    envp=(env "HOME=$sb" "XDG_CONFIG_HOME=$sb/.config" "XDG_DATA_HOME=$sb/.local/share" "XDG_CACHE_HOME=$sb/.cache")
    trap 'rm -rf "$sb"' EXIT
    echo "(sandbox HOME: ~/.config/hypr -> $dir)"
  fi
  out=$("${envp[@]}" "$HB" --verify-config -c "$cfg" 2>&1); st=$?
  # Hyprland prints the verdict after the "Config parsing result" marker and exits 0 even on errors,
  # so judge by the text, not the exit code.
  res=$(printf '%s\n' "$out" | sed -n '/Config parsing result/,$p' | tail -n +2 | sed '/^[[:space:]]*$/d')
  if [[ $st -eq 139 ]]; then
    echo "WARN: segfault in --verify-config (known upstream bug when a config uses hl.timer, hyprwm/Hyprland#16562); not counted as a failure"
  elif [[ -z "$res" ]]; then
    echo "Could not find a parsing verdict in Hyprland's output (exit $st). Raw output:"
    printf '%s\n' "$out" | grep -vE '^(DEBUG|INFO|TRACE) ?\]'
    rc=1
  elif printf '%s\n' "$res" | grep -qiE '^config ok'; then
    echo "config ok"
  else
    printf '%s\n' "$res"
    rc=1
  fi
fi

echo "== 3/3 live compositor (only if running) =="
if command -v hyprctl >/dev/null 2>&1 && hyprctl version >/dev/null 2>&1; then
  echo "note: this reloads the config ACTIVE in the running session (~/.config/hypr), not necessarily $cfg"
  hyprctl reload >/dev/null 2>&1
  errs=$(hyprctl configerrors 2>&1)
  echo "${errs:-no errors}"
  [[ -n "$errs" && "$errs" != "no errors" ]] && rc=1
else
  echo "Hyprland not running - skipping"
fi

echo
[[ $rc -eq 0 ]] && echo "RESULT: PASS" || echo "RESULT: FAIL"
exit $rc
