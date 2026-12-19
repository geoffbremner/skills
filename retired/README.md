# Retired

Skills I no longer use but want to keep. This folder sits outside `skills/`, so Pi and Claude Code don't load them. If a skill had a docs page, it's `docs.md` in the skill's folder.

- [ask-matt](./ask-matt/SKILL.md)
- [chief-of-staff](./chief-of-staff/SKILL.md)
- [claude-handoff](./claude-handoff/SKILL.md)
- [code-review](./code-review/SKILL.md)
- [codebase-design](./codebase-design/SKILL.md)
- [diagnosing-bugs](./diagnosing-bugs/SKILL.md)
- [git-guardrails-claude-code](./git-guardrails-claude-code/SKILL.md)
- [implement](./implement/SKILL.md)
- [implement-spec](./implement-spec/SKILL.md)
- [improve-codebase-architecture](./improve-codebase-architecture/SKILL.md)
- [loop-me](./loop-me/SKILL.md)
- [migrate-to-shoehorn](./migrate-to-shoehorn/SKILL.md)
- [pr](./pr/SKILL.md)
- [research](./research/SKILL.md)
- [resolving-merge-conflicts](./resolving-merge-conflicts/SKILL.md)
- [retro](./retro/SKILL.md)
- [scaffold-exercises](./scaffold-exercises/SKILL.md)
- [setup-matt-pocock-skills](./setup-matt-pocock-skills/SKILL.md)
- [setup-pre-commit](./setup-pre-commit/SKILL.md)
- [setup-ts-deep-modules](./setup-ts-deep-modules/SKILL.md)
- [tdd](./tdd/SKILL.md)
- [to-tickets](./to-tickets/SKILL.md)
- [triage](./triage/SKILL.md)
- [wait-what](./wait-what/SKILL.md)
- [wayfinder](./wayfinder/SKILL.md)
- [wizard](./wizard/SKILL.md)
- [writing-beats](./writing-beats/SKILL.md)
- [writing-for-agents](./writing-for-agents/SKILL.md)
- [writing-fragments](./writing-fragments/SKILL.md)
- [writing-shape](./writing-shape/SKILL.md)

## Retire a skill

From the repository root, for example with `tdd`:

```bash
git mv skills/engineering/tdd retired/tdd
git mv docs/engineering/tdd.md retired/tdd/docs.md   # if it has a docs page
rm ~/.claude/skills/tdd                              # Claude Code link
```

Then remove it from its `skills/` README, add it to the list above, and run `/reload` in Pi.

## Restore a skill

From the repository root, for example with `tdd`:

```bash
git mv retired/tdd skills/engineering/tdd
ln -s "$PWD/skills/engineering/tdd" ~/.claude/skills/tdd
```

Pi needs only the `git mv`, then `/reload`. The link is for Claude Code.
