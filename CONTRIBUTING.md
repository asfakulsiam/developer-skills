# Contributing

1. Open an issue first for any new rule. State the source document and section it comes from: this skill does not invent rules.
2. Edit files under `skills/production-grade-dev/` only, then rebuild the single file: `python3 scripts/build-dist.py`.
3. Run `python3 scripts/check-repo.py` and `bash tests/run.sh`. Both must exit 0.
4. Keep changes small. One concern per pull request, conventional commit prefix, one line under 72 characters.
5. No new dependencies. Bash and the Python standard library only.
