# BarSnap

## North star

A World of Warcraft addon that saves the player's action bars into named presets and restores one
with a click, without wiping bars the player did not ask it to touch. Presets are account-wide or
per-character, and filter what they restore by action category and by bar. Retail only.

## Commands

- `./check.sh` — must pass before a commit. It runs `luacheck .` (config in `.luacheckrc`: a new
  WoW API the addon reads goes in `read_globals`, a global it writes goes in `globals`), the
  `ast-grep scan` rules in `lint-rules/` (no comments; no globals retail removed, so when a patch
  removes one the addon used, add it to `no-removed-wow-globals.yml` with its `C_` replacement),
  the 1000-line cap per Lua file and a grep that fails when a Markdown doc outside
  `release-notes/` and `docs/plans/` repeats the TOC's version or interface number. Needs
  `brew install luacheck ast-grep`.
- `./build.sh` — versioned zip in `build/`.
- `./deploy-local.sh` — build and install into the local AddOns folder (`WOW_ADDONS_DIR` in the
  gitignored `.env`, template `.env.example`).
- No automated tests: a change is proven in game, by the player, after `/reload`. The procedure is
  in [test/TESTING.md](test/TESTING.md) and each feature's steps are in its file below.

## Where things are

The feature map, [docs/features/README.md](docs/features/README.md), joins each player-facing
feature to its code, its in-game proof and its traps. Read the feature's file before changing or
proving it, and update it in the same change when the feature's behavior, entry points or owners
change.

Load order is the file list in `BarSnap.toc`. `Constants.lua` loads first, and
`UI/WindowFactory.lua` before any frame that calls `NS.CreateWindow`. A new dev-only file or folder
goes in the `ignore` list in `.pkgmeta`, or it ships in the release zip.

## Architecture

All files share one namespace, `local _, NS = ...` (`AddonName` in place of `_` where a file uses
it), exposed as `_G.BarSnap` for debugging.

- Presets are read only through `NS.GetActivePresets()`, which follows the active scope. Nothing
  outside `Core.lua` touches `NS.db.presets` or `NS.charDb.presets`.
- Anything that changes the bars checks `NS.CanModifyBars()` first; it refuses during combat
  lockdown with a warning.
- `Engine/` does the data work. `NS.ApplyPreset` is unconditional; the special-bar confirmation
  lives in the UI (`NS.RequestApplyPreset` in `UI/EditorFrame.lua`).
- `UI/MainFrame.lua` lets `ScrollUtil` manage the scroll bar's visibility and anchors. Setting them
  by hand races its callbacks.

## Data model

`BarSnapDB` (account-wide) holds `presets`; `BarSnapCharDB` (per character) holds `presets` and
`scope`, the last scope that character selected. The save handler in `UI/MainFrame.lua` builds a
preset and `ValidatePresets` in `Core.lua` repairs and migrates stored ones. `actions` is sparse,
keyed by slot.

### Slot layout (retail)

Bar N covers slots `(N-1)*12+1` to `N*12`.

| Slots | Bar | What it is |
| --- | --- | --- |
| 1-12 | 1 | Main bar (Action Bar 1) |
| 13-24 | 2 | Main bar page 2, usually unused |
| 25-72 | 3-6 | MultiBar1-4, shown as Action Bar 2-5 in the options; Blizzard's labels do not map 1:1 to the internal MultiBar order |
| 73-120 | 7-10 | Class form and stance pages (Druid forms, Rogue stealth, Warrior stances, Evoker), paged onto Bar 1 in that form, not separate bars |
| 121-132 | 11 | Dragonriding/Skyriding override, vehicle, possess |
| 133-144 | 12 | Reserved, usually empty |
| 145-180 | 13-15 | MultiBar5-7, shown as Action Bar 6-8 |

The UI labels bars 7-12 generically, because which form uses which page varies by class, spec and
version; `/bs debug` shows the real mapping.

## Key design decisions

**Bar filters.** New presets restore bars 1-6 and 13-15 (everything visible in Blizzard's Action
Bars options) and skip bars 7-12. Legacy presets are stricter: during migration any missing bar
entry above 6 defaults to off, because pre-1.2 presets never scanned slots 97-180 and their data
for those bars is unknown.

**Category filters.** `NS.TYPE_MAP` maps both WoW's type names and the stored ones to a category
(WoW returns `"summonmount"`, BarSnap stores `"mount"`, both map to `"mounts"`).

## Releasing

The flow is in the header of `.github/workflows/release.yml`. A GitHub ruleset on `main` requires
a pull request (work lands on `develop`, then a `develop` → `main` PR) and restricts `v*` tags to
admins. Pushing a `v*` tag publishes to CurseForge, Wago and GitHub Releases, so never push one
unless asked. Deploy needs both `CF_API_KEY` and `WAGO_API_KEY`; with one missing the workflow
skips the upload rather than publish to one platform.
