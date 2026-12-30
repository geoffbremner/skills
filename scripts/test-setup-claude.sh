#!/usr/bin/env bash
# Sandbox tests for scripts/setup-claude.sh. Every case runs against a throwaway
# HOME; the real ~/.pi and ~/.claude are never touched.
set -u
unset CDPATH CLAUDE_CONFIG_DIR PI_AGENT_DIR

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
script="$repo_root/scripts/setup-claude.sh"
root="$(mktemp -d)"
trap 'rm -rf "$root"' EXIT

pass=0
fail=0

check() {
  if eval "$2"; then
    printf 'PASS  %s\n' "$1"; pass=$((pass + 1))
  else
    printf 'FAIL  %s\n' "$1"; fail=$((fail + 1))
  fi
}

h="$root/home"
agent="$h/.pi/agent"
claude="$h/.claude"
run() { (HOME="$h" bash "$script" >"$root/out" 2>&1); echo $? >"$root/rc"; }
rc() { cat "$root/rc"; }

# --- Pi not set up ---
mkdir -p "$h"
run
check "no pi: fails" '[[ $(rc) != 0 ]]'
check "no pi: nothing written" '[[ ! -e $claude ]]'

# --- fake Pi install with category folders ---
for s in eng/alpha prod/beta; do
  mkdir -p "$root/repo/skills/$s"
  printf -- '---\nname: %s\ndescription: x\n---\n' "${s#*/}" >"$root/repo/skills/$s/SKILL.md"
done
mkdir -p "$agent"
ln -s "$root/repo/skills" "$agent/skills"
echo "rules" >"$agent/AGENTS.md"
mkdir -p "$claude/skills/synced/b1" "$claude/skills/mine"
printf '{"skills":[{"name":"pdf"},{"name":"docx"}]}\n' >"$claude/skills/synced/b1/manifest.json"
printf '{"theme":"auto","skillOverrides":{"keep":"on"}}\n' >"$claude/settings.json"

run
check "fresh: succeeds" '[[ $(rc) == 0 ]]'
check "fresh: CLAUDE.md imports AGENTS.md" 'grep -qxF "@~/.pi/agent/AGENTS.md" "$claude/CLAUDE.md"'
check "fresh: nested skills flattened" '[[ -L $claude/skills/alpha && -f $claude/skills/beta/SKILL.md ]]'
check "fresh: own skill folder untouched" '[[ -d $claude/skills/mine && ! -L $claude/skills/mine ]]'
check "fresh: synced folder untouched" '[[ -f $claude/skills/synced/b1/manifest.json ]]'
check "fresh: bundled skills off" '[[ $(jq .disableBundledSkills "$claude/settings.json") == true ]]'
check "fresh: synced skills off" '[[ $(jq -r ".skillOverrides[\"anthropic-skills:pdf\"]" "$claude/settings.json") == off ]]'
check "fresh: existing settings kept" '[[ $(jq -r ".theme + .skillOverrides.keep" "$claude/settings.json") == autoon ]]'

run
check "rerun: CLAUDE.md import not duplicated" '[[ $(grep -c . "$claude/CLAUDE.md") == 1 ]]'
check "rerun: settings unchanged" '[[ $(jq -c . "$claude/settings.json" | md5) == $(HOME="$h" bash "$script" >/dev/null 2>&1; jq -c . "$claude/settings.json" | md5) ]]'

mv "$root/repo/skills/prod/beta" "$root/retired-beta"
run
check "retire: stale link removed" '[[ ! -L $claude/skills/beta && -L $claude/skills/alpha ]]'

mkdir -p "$root/repo/skills/prod/alpha"
printf -- '---\nname: alpha\ndescription: x\n---\n' >"$root/repo/skills/prod/alpha/SKILL.md"
run
check "duplicate name: fails" '[[ $(rc) != 0 ]] && grep -q "two skills named alpha" "$root/out"'

printf '\n%d passed, %d failed\n' "$pass" "$fail"
[[ $fail == 0 ]]
