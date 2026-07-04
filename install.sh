#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
bin_home="${XDG_BIN_HOME:-$HOME/.local/bin}"
target_dir="$config_home/git"
target="$target_dir/aliases.gitconfig"
guard="$bin_home/git-safe-push"

need() {
  command -v "$1" >/dev/null 2>&1 || {
    printf 'install: missing %s\n' "$1" >&2
    exit 1
  }
}

need git
need python3
mkdir -p "$target_dir" "$bin_home"

python3 - "$repo_root/aliases.toml" <<'PY'
import sys
import tomllib

with open(sys.argv[1], "rb") as handle:
    data = tomllib.load(handle)

aliases = data.get("alias")
if not isinstance(aliases, dict) or not aliases:
    raise SystemExit("aliases.toml: [alias] must be a non-empty table")

for name, value in aliases.items():
    if not name or not name.replace("-", "").isalnum():
        raise SystemExit("aliases.toml: bad alias name %r" % name)
    if not isinstance(value, str) or not value.strip():
        raise SystemExit("aliases.toml: alias %r must be a string" % name)

print("validated", len(aliases), "aliases")
PY

if [[ -f "$target" ]] && ! cmp -s "$repo_root/aliases.gitconfig" "$target"; then
  backup="$target.bak.$(date +%Y%m%d%H%M%S)"
  cp "$target" "$backup"
  printf 'backup: %s\n' "$backup"
fi

install -m 0644 "$repo_root/aliases.gitconfig" "$target"
install -m 0755 "$repo_root/bin/git-safe-push" "$guard"
printf 'installed aliases: %s\n' "$target"
printf 'installed guard: %s\n' "$guard"
