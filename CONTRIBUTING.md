# Contributing to Krowi's Achievement Filter

The rules for the addon (architecture, offline tooling and code conventions) are in [`CLAUDE.md`](CLAUDE.md), and the rules for one area of the code (data, events, features, localization, tests, release) in [`.claude/rules/`](.claude/rules/); they link the detailed references ([`.claude/tools/README.md`](.claude/tools/README.md), [`Tests/README.md`](Tests/README.md), [`docs/architecture.md`](docs/architecture.md), [`docs/obtainability.md`](docs/obtainability.md)). This file covers the contributor workflow only.

---

## Branching Strategy

| Branch | Purpose |
|--------|---------|
| `main` | The only long-lived branch. All PRs target this, and releases are cut on it. |
| `feature/<description>`, `fix/<issue>-<slug>` | Short-lived branches off `main`, one per change, merged back through a PR. |

PRs go to `main`. Releases are cut on `main`: the Krowi Addon Manager makes the `Release X.Y` commit and tag there.

---

## Commit Convention

This project uses **Conventional Commits** with a custom `data:` type for the most common category of change (achievement/event/zone data additions).

### Commit Types

| Type | When to use |
|------|------------|
| `data:` | Achievement, event, zone, tooltip, transmog set, pet battle link, or build version data additions or updates |
| `feat:` | New user-facing features (filter, widget, option, tab, UI element) |
| `fix:` | Bug fixes |
| `locale:` | Localization string additions or changes |
| `chore:` | Maintenance: TOC version bump, lib updates, file cleanup, gitignore |
| `refactor:` | Code restructuring with no behavior change |
| `test:` | Scenarios, in-game test steps and their fixtures, with no addon code change (a fix's failing scenario first, then the fix) |
| `docs:` | Documentation-only changes (README, how-to guides, comments) |

### Optional Scopes

Add a parenthetical scope to clarify the affected area:

- **Client**: `(retail)`, `(classic)`, `(shared)`
- **Expansion**: `(midnight)`, `(warwithin)`, `(dragonflight)`, etc.

### Examples

```
data(midnight): add 12.0.1 achievements (47)
data(warwithin): add Nerub-ar Palace transmog set links
fix(retail): achievement mouseover error on mousing over linked achievements
fix(classic): sort order incorrect after filter change
feat(retail): add Summary category for recently-added achievements
locale(enUS): add strings for new event filter option
chore: bump interface version to 120001
refactor(gui): extract shared button setup into helper
docs: add how-to guide for adding patch achievements
```

Breaking changes (rare): append `!` after the type/scope, e.g. `feat!: remove legacy saved variable`.

---

## Development Setup

1. Clone the repo into your WoW addons folder (or create a symlink):
   ```
   <WoW Install>\Interface\AddOns\Krowi_AchievementFilter\
   ```
2. Open the folder in VS Code. The workspace is pre-configured with Lua diagnostics for WoW globals.
3. To reload the addon after changes: log in to WoW and run `/reload` in chat.
4. To test on the Classic client, point a symlink (or copy) into the Classic addons folder as well.

---

## How to Test

There is no CI — the WoW client is the runtime. The offline checks and the headless scenario suites ([`.claude/tools/README.md`](.claude/tools/README.md), [`Tests/README.md`](Tests/README.md)) run on the maintainer's machine: they use tooling in a private repo (Krowi_ClaudeKit), so a fork cannot run them, and the maintainer runs them on every PR before merging. Test your change in game, and run `/kaftest <suite>` there (debug mode on) when you touch code a suite covers.

- Enable Lua error reporting: run `/luaerror on` in WoW chat, or use an addon like [BugSack](https://www.curseforge.com/wow/addons/bugsack) + [BugGrabber](https://www.curseforge.com/wow/addons/bug-grabber).
- Test the specific feature or data that was changed by navigating to the relevant tab/category.
- If the change affects both Retail and Classic clients, test both.
- Check the `_Packaging/Changelog.md` and update it with your change.

---

## How to Contribute

Every issue, feature and fix follows the work-item lifecycle in [`docs/sdlc-playbook.md`](docs/sdlc-playbook.md): a brief and a plan in `docs/work/<issue>-<slug>/`, a test-first build, and a PR reviewed against [`REVIEW.md`](REVIEW.md).

1. Fork the repository.
2. Create a branch from `main`: `git checkout -b feature/my-change main` (`fix/<issue>-<slug>` or `feature/<issue>-<slug>` for a work item).
3. Create `docs/work/<issue>-<slug>/` and write the brief, then the plan, shaped like the recent work folders (`brief.md` and `plan.md`, each with its title, a `Status:` line and the same headings).
4. Make your changes following the patterns in [`CLAUDE.md`](CLAUDE.md) and [`.claude/rules/`](.claude/rules/); for a bug, add the scenario that reproduces it before fixing it.
5. Add new Lua files to the appropriate `Files.xml` manifest.
6. Update `_Packaging/Changelog.md` with a brief description of your change.
7. Open a PR targeting `main` and fill out the PR template.

---

## Localization Notes

- All new localization strings go in `Localization/enUS.lua` directly **below** the `-- [[ Exported at ... ]] --` line under the `AUTOGENTOKEN` marker, never above the marker.
- A string that is added or renamed is updated in every locale file (`deDE.lua`, `frFR.lua`, etc.) the same way, directly below its `Exported at` line: carry an existing translation over to a renamed key, and translate a new one.
- Each language has one file: plugin and Classic-only strings go in `Localization/<lang>.lua` too.
- See [`docs/how-to/update-localization.md`](docs/how-to/update-localization.md) for the full guide.

---

## Golden Path Guides

Step-by-step guides for the most common task types live in [`docs/how-to/`](docs/how-to/):

| Guide | When to use |
|-------|------------|
| [`add-patch-achievements.md`](docs/how-to/add-patch-achievements.md) | Adding achievements from a new patch to an existing expansion |
| [`add-expansion.md`](docs/how-to/add-expansion.md) | Adding a brand new expansion's data folder |
| [`add-event.md`](docs/how-to/add-event.md) | Adding a new in-game world event with achievements |
| [`update-localization.md`](docs/how-to/update-localization.md) | Adding or changing localization strings |
