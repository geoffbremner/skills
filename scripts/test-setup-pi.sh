#!/usr/bin/env bash
# Sandbox tests for scripts/setup-pi.sh. Every case runs against a throwaway
# HOME and PI_AGENT_DIR; the real home directory and ~/.pi are never touched.
set -u
unset CDPATH BRAND_FILE

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
script="$repo_root/scripts/setup-pi.sh"
root="$(mktemp -d)"
trap 'rm -rf "$root"' EXIT

pass=0
fail=0
n=0
sb=""
t=""
marker="private""-brand-$$"

git_before="$(git -C "$repo_root" status --porcelain 2>/dev/null || true)"

check() {
  if eval "$2"; then
    printf 'PASS  %s\n' "$1"
    pass=$((pass + 1))
  else
    printf 'FAIL  %s\n' "$1"
    fail=$((fail + 1))
  fi
}

new_sandbox() {
  n=$((n + 1))
  sb="$root/$n"
  t="$sb/home/.pi/agent/AGENTS_BRAND.md"
  mkdir -p "$sb/home" "$sb/work"
}

run() {
  (cd "$sb/work" && HOME="$sb/home" PI_AGENT_DIR="$sb/home/.pi/agent" SHELL=/bin/zsh \
    bash "$script" >"$sb/out" 2>&1)
  echo $? >"$sb/rc"
}

rc() { cat "$sb/rc"; }

# --- fresh install, rerun, BRAND_FILE ---
new_sandbox
run
check "fresh: template copied as regular file" '[[ -f $t && ! -L $t && $(rc) == 0 ]]'
check "fresh: copy matches template" 'cmp -s "$t" "$repo_root/agents/AGENTS_BRAND.md"'
echo "my edits" >>"$t"
run
check "rerun: user edits kept" 'grep -q "my edits" "$t"'

mkdir -p "$sb/vault"
printf '%s\n' "$marker" >"$sb/vault/v.md"
BRAND_FILE="$sb/vault/v.md" run
check "BRAND_FILE: linked to private file" '[[ -L $t && $(readlink "$t") == "$(cd "$sb/vault" && pwd -P)/v.md" ]]'
check "BRAND_FILE: private file untouched" '[[ $(cat "$sb/vault/v.md") == "$marker" ]]'
check "BRAND_FILE: nothing private copied into repo" '! grep -rq --exclude-dir=.git "$marker" "$repo_root"'
BRAND_FILE="$sb/vault/v.md" run
check "BRAND_FILE rerun: rc 0" '[[ $(rc) == 0 ]]'
BRAND_FILE="$sb/nope.md" run
check "missing BRAND_FILE: rc 1" '[[ $(rc) == 1 ]]'
BRAND_FILE="$t" run
check "BRAND_FILE=target: rc 1" '[[ $(rc) == 1 ]]'
BRAND_FILE="$repo_root/agents/AGENTS_BRAND.md" run
check "BRAND_FILE=repo template: rc 1" '[[ $(rc) == 1 ]]'

# --- A: alias symlink to the filled-in target ---
new_sandbox
run
printf 'filled in\n' >"$t"
ln -s "$t" "$sb/alias.md"
BRAND_FILE="$sb/alias.md" run
check "A: BRAND_FILE alias of target: rc 1" '[[ $(rc) == 1 ]]'
check "A: target still regular file with content" '[[ -f $t && ! -L $t && $(cat "$t") == "filled in" ]]'
check "A: no backup created" '! compgen -G "$t.backup-*" >/dev/null'

# --- B: CDPATH must not redirect relative BRAND_FILE ---
new_sandbox
mkdir -p "$sb/work/sub" "$sb/cdp/sub"
printf 'right\n' >"$sb/work/sub/v.md"
printf 'wrong\n' >"$sb/cdp/sub/v.md"
CDPATH="$sb/cdp" BRAND_FILE="sub/v.md" run
link="$(readlink "$t" 2>/dev/null || true)"
check "B: CDPATH: link resolves to intended file" '[[ -L $t && $(cat "$t" 2>/dev/null) == "right" ]]'
check "B: CDPATH: link target has no newline" '[[ $link != *$'"'"'\n'"'"'* ]]'

# --- C: missing BRAND_FILE has no side effects ---
new_sandbox
BRAND_FILE="$sb/nope.md" run
check "C: missing BRAND_FILE: rc 1" '[[ $(rc) == 1 ]]'
check "C: no shell rc file created" '[[ ! -e $sb/home/.zshenv && ! -e $sb/home/.bashrc ]]'
check "C: no skills link" '[[ ! -e $sb/home/.pi/agent/skills && ! -L $sb/home/.pi/agent/skills ]]'
check "C: no AGENTS links" '! compgen -G "$sb/home/.pi/agent/AGENTS*.md" >/dev/null'

# --- repo untouched ---
git_after="$(git -C "$repo_root" status --porcelain 2>/dev/null || true)"
check "repo git status unchanged by the run" '[[ $git_before == "$git_after" ]]'

printf 'RESULT pass=%d fail=%d\n' "$pass" "$fail"
[[ $fail -eq 0 ]]
