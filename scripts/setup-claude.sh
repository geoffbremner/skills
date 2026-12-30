#!/usr/bin/env bash
# Make Claude Code behave like Pi: same agent instructions, same skills,
# none of Claude Code's bundled or account-synced skills.
# Run ./scripts/setup-pi.sh first; this reads everything from the Pi agent dir.
set -euo pipefail

agent_dir="${PI_AGENT_DIR:-$HOME/.pi/agent}"
claude_dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
skills_dir="$claude_dir/skills"
settings="$claude_dir/settings.json"
claude_md="$claude_dir/CLAUDE.md"

if [[ ! -e "$agent_dir/AGENTS.md" || ! -d "$agent_dir/skills" ]]; then
  printf 'Error: Pi is not set up at %s; run ./scripts/setup-pi.sh first\n' "$agent_dir" >&2
  exit 1
fi
command -v jq >/dev/null || { printf 'Error: jq is required\n' >&2; exit 1; }

mkdir -p "$skills_dir"

# --- Agent instructions: CLAUDE.md imports Pi's AGENTS.md ---
agents_md="$agent_dir/AGENTS.md"
[[ "$agents_md" == "$HOME/"* ]] && agents_md="~/${agents_md#"$HOME/"}"
import_line="@$agents_md"
if grep -qxF "$import_line" "$claude_md" 2>/dev/null; then
  printf 'CLAUDE.md already imports %s\n' "$agent_dir/AGENTS.md"
else
  printf '%s\n' "$import_line" >>"$claude_md"
  printf 'CLAUDE.md now imports %s\n' "$agent_dir/AGENTS.md"
fi

# --- Skills: Claude Code only finds <skills>/<name>/SKILL.md, so flatten ---
# Pi's category folders into one link per skill.
seen=" "
while IFS= read -r skill_md; do
  case "/${skill_md#"$agent_dir/skills/"}" in */.*) continue ;; esac
  src="$(dirname "$skill_md")"
  name="$(basename "$src")"
  case "$seen" in *" $name "*)
    printf 'Error: two skills named %s; rename one\n' "$name" >&2; exit 1 ;;
  esac
  seen+="$name "
  target="$skills_dir/$name"
  if [[ -L "$target" ]]; then
    [[ "$(readlink "$target")" == "$src" ]] && continue
    rm "$target"
  elif [[ -e "$target" ]]; then
    printf 'Skipped %s: %s exists and is not a link\n' "$name" "$target" >&2
    continue
  fi
  ln -s "$src" "$target"
  printf 'Linked skill %s\n' "$name"
done < <(find -L "$agent_dir/skills" -name SKILL.md | sort)

# Drop links to skills that left Pi (retired or renamed).
for link in "$skills_dir"/*; do
  [[ -L "$link" ]] || continue
  case "$(readlink "$link")" in "$agent_dir/skills/"*) ;; *) continue ;; esac
  case "$seen" in *" $(basename "$link") "*) continue ;; esac
  rm "$link"
  printf 'Removed stale skill link %s\n' "$(basename "$link")"
done

# --- Settings: turn off bundled skills and skills synced from claude.ai ---
synced=()
for manifest in "$skills_dir"/synced/*/manifest.json; do
  [[ -f "$manifest" ]] || continue
  while IFS= read -r n; do synced+=("anthropic-skills:$n"); done \
    < <(jq -r '.skills[].name' "$manifest")
done

[[ -s "$settings" ]] || printf '{}\n' >"$settings"
tmp="$(mktemp "$settings.XXXXXX")"
jq --args '
  .disableBundledSkills = true
  | .skillOverrides = ((.skillOverrides // {}) + ($ARGS.positional
      | map({key: ., value: "off"}) | from_entries))
' "plugin-authoring" ${synced[@]+"${synced[@]}"} <"$settings" >"$tmp"
mv "$tmp" "$settings"
printf 'Turned off bundled skills and %d synced skills in %s\n' "${#synced[@]}" "$settings"

printf 'Claude Code is configured from %s\n' "$agent_dir"
printf 'Restart Claude Code to load the changes.\n'
