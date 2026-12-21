---

👤 **Author:** Geoff Bremner  
🔗 **Connect:** https://linktr.ee/gbaudio  
🤖 **Built with Gemini and Anthropic models.**

---

# Pi Integration Guide

This is a lightweight implementation of skills, originally forked from Matt Pocock skills, purposely focussed on pi.dev, used and maintained by Geoff Bremner. Geoff Bremner modifies these skills and AGENT instructions to fit his workflow.

## Step 0: Install Pi

Visit [pi.dev](https://pi.dev/) and follow the installation instructions for your platform.

## Step 1: Clone this Repository

```bash
cd ~/Documents
git clone https://github.com/geoffbremner/skills
cd skills
```

This document:
- Is LLM friendly, but can be done manually.
- has only been tested on macOS
- works from any clone location

## Step 2: Link Skills to Pi

Run the setup script from the repository root:

```bash
./scripts/setup-pi.sh
```

The script links Pi's standard global skill directory (`~/.pi/agent/skills`) to this repository. If an existing skills directory is found, it is moved to a timestamped backup before the link is created. The script is safe to run again and supports a custom Pi agent directory via `PI_AGENT_DIR`.

The script also adds `export TMPDIR=/tmp` to your shell startup file (`~/.zshenv` for zsh, `~/.bashrc` for bash) if it isn't already there. This changes the temp directory for every new shell, replacing the macOS default under `/var/folders/`. It's generally fine, but open a new shell after running the script.

All repository skills are discovered recursively. Retired skills live in `retired/`, outside `skills/`, so they are not loaded.

## Step 3: Agent Instructions

The setup script automatically links the shared agent instructions for all workflows except Brand, which is copied:

1. **Obsidian Knowledge** — My workflow for maintaining knowledge, vault organization, and documentation. Inspired by Nick Milo.
2. **Software Engineering** — My workflow for code, debugging, and infrastructure. Inspired by Matt Pocock and Andrej Karpathy.
3. **Files** — A workflow for managing multiple external physical drives.
4. **Brand** — A workflow for drafting public posts in your brand voice.

The linked files are:

```text
~/.pi/agent/AGENTS.md
~/.pi/agent/AGENTS_OBSIDIAN.md
~/.pi/agent/AGENTS_SOFTWARE.md
~/.pi/agent/AGENTS_FILES.md
```

This ensures that upon Pi launch, you specify working on software, knowledge, file management, posts, or a hybrid of these. Because the listed files are links, updates pulled into the repository are used automatically after restarting Pi or running `/reload`.

To check the setup script, run `./scripts/test-setup-pi.sh`; it uses a throwaway `HOME` and never touches your real `~/.pi`.

## Step 4: Verify Skills Installation

Reload skills in pi:
```
/reload
```
Then verify skills are loaded by asking:
```
What skills do you have available?
```
## Step 5: Add extensions:

### curl.md
```bash
pi install npm:@curl.md/pi
```
This allows you to paste URLs and pi will fetch them. This is Geoff's must-have tool for pi.
#### TEST in pi:
```bash
Read the curl.md Pi extension docs and summarize how it works.
https://curl.md/docs/plugins/pi
```
### token usage dashboard
```
pi install npm:pi-token-usage
```
#### TEST in pi:
```bash
/usage
```
## Step 6: Add external skills

These live in their own repositories, not in this one.

### herdr
[Source](https://github.com/herdrdev/herdr/blob/HEAD/skills/herdr/SKILL.md). Lets an agent control [Herdr](https://herdr.dev), a terminal multiplexer for coding agents.
```bash
npx skills add herdrdev/herdr --skill herdr -g
```

## Bonus: Claude Code

After Step 2, run:
```bash
./scripts/setup-claude.sh
```
Claude Code then uses Pi's agent instructions and skills, with its own built-in skills off. Rerun after adding or renaming a skill, then restart Claude Code.

## Troubleshooting

### Skills not showing up?

1. Confirm the global skills directory points to this clone:
   ```bash
   readlink ~/.pi/agent/skills
   ```
2. If the link is missing or points to an old clone, run this again from the repository root:
   ```bash
   ./scripts/setup-pi.sh
   ```
3. Restart Pi or run `/reload`.
4. Verify that skills have valid `SKILL.md` frontmatter with both `name` and `description` fields.

### Skill collisions from another global directory

Pi also discovers skills from `~/.agents/skills`. If you have an unrelated skills directory there, it can cause name collisions with this repository's skills. The setup script does not modify or remove unrelated skill directories.

If collisions remain after setup, inspect the other global skill directory:

```bash
find ~/.agents/skills -name SKILL.md -print
```
