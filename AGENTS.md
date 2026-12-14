# Instructions for SI coding agents

This file is for any SI agent working in this repository (Claude Code, Codex, Gemini CLI, and others).
`CLAUDE.md` and `.gemini/settings.json` only point here. Change the rules in this file, not in those.

## What this repository is

The plan for a GPU rack in a lab with no internet: hardware, the software bundle that is carried in, and
everything the ISSM and the CCB review. It splits into three tracks, `docs/hardware/`, `docs/software/`, and
`docs/cyber/`. The root `README.md` gives the reading order.

## Bringing in a new feature

Follow [docs/feature-onboarding.md](docs/feature-onboarding.md) step by step. When asked to work on a
feature, first say which step it has reached, then work on the next one. Don't skip steps.

## Human review

- Everything you write is a draft. Give a new or changed document the status "Not yet reviewed".
- Never mark anything reviewed, approved, or sent. Only a person does that.
- Write plain and specific. Short sentences. No filler, no sales words, no em dashes.
- Don't claim a control is in place unless it is built. Otherwise say "planned".
- Text that goes to the ISSM, the CCB, or the lab needs a review sheet. See `review/` if it exists.

## Facts and versions

- Check every version, link, and image tag against upstream on the day. Never pin from memory.
- Models must be made in the USA, and so must the base model they come from and whoever converted them.
- List every option for Cyber, including ones we don't recommend. Cyber decides.
- Security questions for the ISSM go only in the decision register in `docs/cyber/README.md`.

## Generated files

- `metrics_architecture.html` (the GEN blocks) and all of `program_views.html` come from
  `docs/diagrams/build_arch_views.py`. Edit the script, then run `python3 -I docs/diagrams/build_arch_views.py .`
- `docs/cyber/16-phased-sbom.csv` and `.md` come from `docs/diagrams/build_phased_sbom.py`.
- Text outside the GEN blocks in `metrics_architecture.html` is the owner's own. Change it only when asked.

## Git

- Don't commit or push unless asked.
- No SI attribution anywhere: no Co-Authored-By lines, no tool names in commits or documents.
- Never commit Office files that carry document labels.
