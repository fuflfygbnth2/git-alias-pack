#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

fail() {
  printf 'not ok: %s\n' "$1" >&2
  exit 1
}

pass() {
  printf 'ok: %s\n' "$1"
}

[[ -f "$root/.gitconfig" ]] || fail "missing .gitconfig"
[[ -f "$root/aliases.gitconfig" ]] || fail "missing aliases.gitconfig"
[[ -x "$root/bin/git-safe-push" ]] || fail "guard is not executable"

python3 - "$root/aliases.toml" <<'PY'
import sys
import tomllib

with open(sys.argv[1], "rb") as handle:
    data = tomllib.load(handle)

assert data["meta"]["entry"].startswith("~/.config/git/")
assert len(data["alias"]) >= 10
PY
pass "toml parses"

git config --file "$root/aliases.gitconfig" --get alias.pushf | grep -qx "push --force-with-lease" || fail "pushf alias"
pass "aliases load"

HOME="$tmp/home" XDG_CONFIG_HOME="$tmp/config" XDG_BIN_HOME="$tmp/bin" "$root/install.sh" >/dev/null
[[ -f "$tmp/config/git/aliases.gitconfig" ]] || fail "install did not write aliases"
[[ -x "$tmp/bin/git-safe-push" ]] || fail "install did not write guard"
pass "install writes files"

HOME="$tmp/home" XDG_CONFIG_HOME="$tmp/config" XDG_BIN_HOME="$tmp/bin" "$root/install.sh" >/dev/null
pass "second install"

mkdir -p "$tmp/repo"
git -C "$tmp/repo" init -q -b main
git -C "$tmp/repo" -c user.name=Tester -c user.email=local commit --allow-empty -q -m init

if "$tmp/bin/git-safe-push" origin main 2>"$tmp/err"; then
  fail "guard allowed protected branch"
fi
grep -q "refusing protected branch" "$tmp/err" || fail "missing protected branch message"
pass "protected branch blocked"
