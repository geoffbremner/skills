#!/usr/bin/env bash
set -euo pipefail

repo_root="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
skills_source="$repo_root/skills"
agent_dir="${PI_AGENT_DIR:-$HOME/.pi/agent}"
voice_target="$agent_dir/AGENTS_VOICE.md"

if [[ -n "${VOICE_FILE:-}" ]]; then
  if [[ ! -f "$VOICE_FILE" ]]; then
    printf 'Error: VOICE_FILE not found at %s\n' "$VOICE_FILE" >&2
    exit 1
  fi
  voice_dir="$(CDPATH= cd -- "$(dirname -- "$VOICE_FILE")" && pwd -P)"
  voice_source="$voice_dir/$(basename -- "$VOICE_FILE")"
  if [[ "$voice_source" -ef "$repo_root/agents/AGENTS_VOICE.md" ]]; then
    printf 'Error: VOICE_FILE is the repo template; copy it elsewhere first\n' >&2
    exit 1
  fi
  if [[ ( "$voice_dir" -ef "$agent_dir" && "$(basename -- "$VOICE_FILE")" == "AGENTS_VOICE.md" ) \
     || ( -f "$voice_target" && ! -L "$voice_target" && "$voice_source" -ef "$voice_target" ) ]]; then
    printf 'Error: VOICE_FILE is the install target %s; keep your file elsewhere\n' "$voice_target" >&2
    exit 1
  fi
fi

tmpdir_line='export TMPDIR=/tmp'
case "$(basename "${SHELL:-}")" in
  zsh) shell_rc="$HOME/.zshenv" ;;
  bash) shell_rc="$HOME/.bashrc" ;;
  *) shell_rc="" ;;
esac

if [[ -n "$shell_rc" ]]; then
  if grep -qxF "$tmpdir_line" "$shell_rc" 2>/dev/null; then
    printf 'TMPDIR already set in %s\n' "$shell_rc"
  else
    printf '\n%s\n' "$tmpdir_line" >> "$shell_rc"
    printf 'Added TMPDIR=/tmp to %s\n' "$shell_rc"
  fi
else
  printf 'Unknown shell %s; add %s to your shell profile manually\n' "${SHELL:-unknown}" "$tmpdir_line"
fi

if [[ ! -d "$skills_source" ]]; then
  printf 'Error: skills directory not found at %s\n' "$skills_source" >&2
  exit 1
fi

mkdir -p "$agent_dir"

backup_path() {
  local target="$1"
  local backup="$target.backup-$(date +%Y%m%d-%H%M%S)"
  local suffix=1

  while [[ -e "$backup" || -L "$backup" ]]; do
    backup="$target.backup-$(date +%Y%m%d-%H%M%S)-$suffix"
    suffix=$((suffix + 1))
  done

  printf '%s\n' "$backup"
}

link_path() {
  local source="$1"
  local target="$2"

  if [[ -L "$target" ]] && [[ "$(readlink "$target")" == "$source" ]]; then
    return
  fi

  if [[ -e "$target" || -L "$target" ]]; then
    local backup
    backup="$(backup_path "$target")"
    mv "$target" "$backup"
    printf 'Existing %s moved to %s\n' "$(basename "$target")" "$backup"
  fi

  ln -s "$source" "$target"
}

link_path "$skills_source" "$agent_dir/skills"
link_path "$repo_root/agents/AGENTS.md" "$agent_dir/AGENTS.md"
link_path "$repo_root/agents/AGENTS_OBSIDIAN.md" "$agent_dir/AGENTS_OBSIDIAN.md"
link_path "$repo_root/agents/AGENTS_SOFTWARE.md" "$agent_dir/AGENTS_SOFTWARE.md"
link_path "$repo_root/agents/AGENTS_FILES.md" "$agent_dir/AGENTS_FILES.md"

if [[ -n "${VOICE_FILE:-}" ]]; then
  link_path "$voice_source" "$voice_target"
  printf 'Linked VOICE_FILE %s\n' "$voice_source"
elif [[ ! -e "$voice_target" && ! -L "$voice_target" ]]; then
  cp "$repo_root/agents/AGENTS_VOICE.md" "$voice_target"
  printf 'Copied voice template to %s, fill it in\n' "$voice_target"
elif [[ -L "$voice_target" && ! -e "$voice_target" ]]; then
  printf 'Warning: %s is a broken symlink; fix it or rerun with VOICE_FILE=/path\n' "$voice_target" >&2
else
  printf 'Kept existing %s\n' "$voice_target"
fi

printf 'Pi is configured to use skills from %s\n' "$skills_source"
printf 'Primary agent instructions linked from %s/agents\n' "$repo_root"
printf 'Restart Pi or run /reload to load the changes.\n'
