#!/usr/bin/env bash
# PostToolUse hook: syntax-check any .lua file Claude just edited.
# Exit 2 + stderr => Claude sees the error and must fix it.
f=$(jq -r '.tool_input.file_path // empty' 2>/dev/null)
[[ "$f" == *.lua && -f "$f" ]] || exit 0
command -v luac >/dev/null 2>&1 || command -v luac5.4 >/dev/null 2>&1 || exit 0
LUAC=$(command -v luac || command -v luac5.4)
if ! out=$("$LUAC" -p "$f" 2>&1); then
  echo "Lua syntax error in $f:" >&2
  echo "$out" >&2
  exit 2
fi
if grep -nE '^\s*(bind[a-z]*|exec-once|exec|windowrulev2?|source)\s*=' "$f" >/dev/null; then
  echo "hyprlang syntax found in $f (Hyprland 0.55+ needs Lua: hl.bind, hl.on, hl.window_rule, require). Fix it." >&2
  grep -nE '^\s*(bind[a-z]*|exec-once|exec|windowrulev2?|source)\s*=' "$f" >&2
  exit 2
fi
exit 0
