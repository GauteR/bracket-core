# Releasing PvP Brackets Core

`bracket-core` is one module of the **PvP Brackets** addon. Treat PvP Brackets as a single addon in user-facing text; it is published as separate CurseForge projects (one per module) so that each project can have its own GitHub webhook.

Local packaging uses [BigWigsMods/packager](https://github.com/BigWigsMods/packager) (`.release/release.sh`, pinned **v2.7.0**). CurseForge packaging and upload happen from the pushed release tag through the CurseForge GitHub webhook. The scripts never upload to CurseForge and hold no token.

## Prerequisites

- `bash` (Git Bash on Windows, not the WSL launcher), `git`
- `lua` on PATH (tests and the changelog step; needed even with `--skip-tests`)
- `zip` on PATH (or Python as fallback for a real ZIP)
- `gh`, authenticated (`gh auth login`), for the GitHub Release step of a real release
- Run releases from the **primary checkout**, not a linked worktree (packager needs a `.git` directory)

## One-time setup (per module)

1. Create the CurseForge project for `bracket-core`.
2. Set up the CurseForge GitHub webhook on this repository, tied to that project's API key. Follow CurseForge's own documentation; the key lives only in the webhook setup, never in this repository.
3. Add `## X-Curse-Project-ID: <id>` to [`bracket-core/bracket-core.toc`](../bracket-core/bracket-core.toc).

## Release

```bash
./scripts/release.sh --dry-run     # tests + local zip, no commit/tag/push/gh
./scripts/release.sh               # tests, CHANGELOG, tag v<VERSION>, push tag, GitHub Release
```

Bump `VERSION` in `bracket-core/Config.lua` first (keep it on its own line). A real release:

1. runs every `tests/test_*.lua`
2. updates `CHANGELOG.md` from conventional commits since the previous `v*` tag and commits it if changed
3. creates the annotated tag `v<VERSION>` on HEAD if missing and pushes it to `origin`
4. builds the zip (`.pkgmeta`: `package-as: bracket-core`)
5. creates a GitHub Release with the changelog notes and the zip

The pushed tag triggers the CurseForge webhook. `CHANGELOG.md` and `.pkgmeta` are read on the tagged commit, so the changelog commit comes before the tag.

## Local install

```bash
./scripts/publish-local.sh         # or scripts/publish-local.ps1
```

Set the Forever AddOns folder with `--destination`, `BRACKET_CORE_FOREVER_ADDONS`, or `scripts/forever-addons.path` (copy from `forever-addons.path.example`). Then `/reload` in game.

## Shared scripts

`scripts/`, `.release/`, `.pkgmeta`, `.luarc.json`, `.gitignore`, `LICENSE` and this file are rendered from `bracket-core/templates/common`. Do not hand-edit them in one module; change the template and run `bracket-core/scripts/sync-common.sh`.
