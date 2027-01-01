#!/usr/bin/env bash
set -euo pipefail

repo_root="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
skills_source="$repo_root/skills"
agent_dir="${PI_AGENT_DIR:-$HOME/.pi/agent}"
brand_target="$agent_dir/AGENTS_BRAND.md"

if [[ -n "${BRAND_FILE:-}" ]]; then
  if [[ ! -f "$BRAND_FILE" ]]; then
    printf 'Error: BRAND_FILE not found at %s\n' "$BRAND_FILE" >&2
    exit 1
  fi
  brand_dir="$(CDPATH= cd -- "$(dirname -- "$BRAND_FILE")" && pwd -P)"
  brand_source="$brand_dir/$(basename -- "$BRAND_FILE")"
  if [[ "$brand_source" -ef "$repo_root/agents/AGENTS_BRAND.md" ]]; then
    printf 'Error: BRAND_FILE is the repo template; copy it elsewhere first\n' >&2
    exit 1
  fi
  if [[ ( "$brand_dir" -ef "$agent_dir" && "$(basename -- "$BRAND_FILE")" == "AGENTS_BRAND.md" ) \
     || ( -f "$brand_target" && ! -L "$brand_target" && "$brand_source" -ef "$brand_target" ) ]]; then
    printf 'Error: BRAND_FILE is the install target %s; keep your file elsewhere\n' "$brand_target" >&2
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
link_path "$repo_root/agents/AGENTS_MANIFEST.md" "$agent_dir/AGENTS_MANIFEST.md"

if [[ -n "${BRAND_FILE:-}" ]]; then
  link_path "$brand_source" "$brand_target"
  printf 'Linked BRAND_FILE %s\n' "$brand_source"
elif [[ ! -e "$brand_target" && ! -L "$brand_target" ]]; then
  cp "$repo_root/agents/AGENTS_BRAND.md" "$brand_target"
  printf 'Copied brand template to %s, fill it in\n' "$brand_target"
elif [[ -L "$brand_target" && ! -e "$brand_target" ]]; then
  printf 'Warning: %s is a broken symlink; fix it or rerun with BRAND_FILE=/path\n' "$brand_target" >&2
else
  printf 'Kept existing %s\n' "$brand_target"
fi

printf 'Pi is configured to use skills from %s\n' "$skills_source"
printf 'Primary agent instructions linked from %s/agents\n' "$repo_root"
printf 'Restart Pi or run /reload to load the changes.\n'
