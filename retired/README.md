# Retired

Skills I no longer use but want to keep. This folder sits outside `skills/`, so Pi and Claude Code don't load them.

## engineering

- [ask-matt](./engineering/ask-matt/SKILL.md)
- [code-review](./engineering/code-review/SKILL.md)
- [codebase-design](./engineering/codebase-design/SKILL.md)
- [diagnosing-bugs](./engineering/diagnosing-bugs/SKILL.md)
- [implement](./engineering/implement/SKILL.md)
- [implement-spec](./engineering/implement-spec/SKILL.md)
- [improve-codebase-architecture](./engineering/improve-codebase-architecture/SKILL.md)
- [pr](./engineering/pr/SKILL.md)
- [resolving-merge-conflicts](./engineering/resolving-merge-conflicts/SKILL.md)
- [retro](./engineering/retro/SKILL.md)
- [setup-matt-pocock-skills](./engineering/setup-matt-pocock-skills/SKILL.md)
- [tdd](./engineering/tdd/SKILL.md)
- [to-spec](./engineering/to-spec/SKILL.md)
- [to-tickets](./engineering/to-tickets/SKILL.md)
- [triage](./engineering/triage/SKILL.md)
- [wayfinder](./engineering/wayfinder/SKILL.md)
- [wizard](./engineering/wizard/SKILL.md)

## productivity

- [to-questionnaire](./productivity/to-questionnaire/SKILL.md)
- [wait-what](./productivity/wait-what/SKILL.md)
- [writing-for-agents](./productivity/writing-for-agents/SKILL.md)

## misc

- [git-guardrails-claude-code](./misc/git-guardrails-claude-code/SKILL.md)
- [migrate-to-shoehorn](./misc/migrate-to-shoehorn/SKILL.md)
- [scaffold-exercises](./misc/scaffold-exercises/SKILL.md)
- [setup-pre-commit](./misc/setup-pre-commit/SKILL.md)

## in-progress

- [chief-of-staff](./in-progress/chief-of-staff/SKILL.md)
- [claude-handoff](./in-progress/claude-handoff/SKILL.md)
- [loop-me](./in-progress/loop-me/SKILL.md)
- [setup-ts-deep-modules](./in-progress/setup-ts-deep-modules/SKILL.md)
- [writing-beats](./in-progress/writing-beats/SKILL.md)
- [writing-fragments](./in-progress/writing-fragments/SKILL.md)
- [writing-shape](./in-progress/writing-shape/SKILL.md)

## Restore a skill

From the repository root, for example with `tdd`:

```bash
mkdir -p skills/engineering
git mv retired/engineering/tdd skills/engineering/tdd
ln -s "$PWD/skills/engineering/tdd" ~/.claude/skills/tdd
```

Pi needs only the `git mv`, then `/reload`. The link is for Claude Code. If the skill has a docs page, move it back from `retired/docs/`.
