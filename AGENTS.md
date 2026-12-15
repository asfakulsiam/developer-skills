# AGENTS.md

## Using the skill

For every build, fix, design, database, architecture, copy, SEO, security or launch task, read `skills/production-grade-dev/SKILL.md` first and follow it in order: audit, plan, approval, build, gates. Do not skip the approval gate (§15). Do not hand back work that fails `scripts/slop-check.sh` or a §11 checklist.

## Working on this repository

- The installable skill lives only in `skills/production-grade-dev/`. Do not add a root `SKILL.md`: it would shadow the nested skill for `npx skills add`.
- The folder name must equal `name` in the SKILL.md front matter.
- `SKILL.md` is the router. Long material goes in `checklists/` or `reference/` and is linked from it.
- A version bump changes `skills/production-grade-dev/VERSION`, the SKILL.md `metadata.version`, every manifest (`.claude-plugin/`, `.codex-plugin/`, `.cursor-plugin/`, `gemini-extension.json`) and `llms.txt` together, with a `CHANGELOG.md` entry.
- After any edit to the skill, run `python3 scripts/build-dist.py` and commit `dist/`.
- Before every commit, run `python3 scripts/check-repo.py` and `bash tests/run.sh`. Both must exit 0.
- Commits: conventional prefix, one line under 72 characters.
- Zero runtime dependencies: bash and the Python standard library only.
