#!/usr/bin/env bash
# Link oc-agent into this machine: the `oc` command onto PATH, and the skill
# into whichever agent harnesses are installed.
#
# Idempotent. Re-run after a pull. Nothing is copied, everything is a symlink
# back into this checkout, so editing a file here changes behaviour at once.
#
# SPDX-License-Identifier: AGPL-3.0-or-later
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bin_dir="${OC_INSTALL_BIN:-$HOME/.local/bin}"

mkdir -p "$bin_dir"
ln -sfn "$repo/bin/oc" "$bin_dir/oc"
echo "linked $bin_dir/oc"

case ":$PATH:" in
  *":$bin_dir:"*) ;;
  *) echo "note: $bin_dir is not on your PATH" >&2 ;;
esac

link_skill() {
  local dest_root="$1" label="$2"
  [ -d "$dest_root" ] || return 0
  mkdir -p "$dest_root/$3"
  local dest="$dest_root/$3/opencode-subagent"
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    echo "skip $label (a real directory is already at $dest)" >&2
    return 0
  fi
  ln -sfn "$repo/skills/opencode-subagent" "$dest"
  echo "linked the skill into $label"
}

link_skill "${CLAUDE_CONFIG_DIR:-$HOME/.claude}" "Claude Code" "skills"
link_skill "${XDG_CONFIG_HOME:-$HOME/.config}/opencode" "opencode" "skill"

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/oc-agent"
if [ ! -f "$config_dir/config" ]; then
  mkdir -p "$config_dir"
  cp "$repo/config.example" "$config_dir/config"
  echo "wrote a starter config at $config_dir/config"
fi

if ! command -v opencode >/dev/null 2>&1; then
  echo
  echo "opencode is not on PATH. Install it from https://opencode.ai," >&2
  echo "or point OC_BIN at it in $config_dir/config." >&2
fi
