# BarSnap testability contract

Features and how to prove each: [docs/features/README.md](../docs/features/README.md).

## Unit

None. The addon runs only inside the WoW client, so there is no test runner. `./check.sh` is the
static gate (lint, banned globals, no comments, file length, version copies in docs); it proves
nothing about behavior.

## Targets

### wow-retail

Platform: the retail World of Warcraft client, on the player's machine
Driver: none. Agents cannot log in or drive the client; the player runs every proof by hand.

**Launch.** `./deploy-local.sh` (needs `WOW_ADDONS_DIR` in `.env`), then `/reload` in game or start
the client. Ready when chat prints `BarSnap: Loaded — /bs to open`.
**Doctor.** `/bs` opens the `BarSnap` window, and the BarSnap settings page shows the version in
`BarSnap.toc`. A different version means the client loaded an old copy.
**Auth.** The player's own Battle.net login. Not automatable.
**Seed / reset.** No seed. Saved data is `BarSnapDB` (account) and `BarSnapCharDB` (character),
written by the game under `WTF/Account/<account>/` on `/reload` or logout. Reset by deleting test
presets with the trash button; for a clean start, delete the `BarSnap.lua` files there while the
client is closed.
**Fixture.** None. Proofs use the character's real spells, macros, items, mounts and toys; combat
comes from a training dummy.
**Routes.** `/bs`, `/barsnap`, `/bs debug`; `Options`, `AddOns`, `BarSnap` in the game menu.
**Handles.** Global frame names passed to `CreateFrame` and `NS.CreateWindow`
(`BarSnapMainFrame`, `BarSnapEditorFrame`, `BarSnapIconPicker`, `BarSnapPreserveLayout`,
`BarSnapSettingsPanel`) and the popup names in `Constants.lua`. The namespace is `_G.BarSnap`, so
`/dump BarSnap.GetActivePresets()` and `/dump BarSnapCharDB.scope` read state directly.
**Run.** None.
**Artifacts.** `/chatlog` writes chat, including `/bs debug` output, to `Logs/WoWChatLog.txt` in
the game folder; screenshots go to `Screenshots/`.
**Cleanup.** Delete the presets the run created; `/chatlog` again to stop logging.
**Evidence standards.** Click the real buttons; `/dump` and `/bs debug` confirm what was stored or
placed. A chat line such as `Applied '<name>'` is not proof that the bars changed; read them.

## Decisions and learned rules

- Agents prove a change with `./check.sh` and hand the feature file's How to prove it steps to the
  player, who runs them after `/reload`. In-game results are reported as not run until the player
  confirms them.

## Not covered

- Every feature, by any automated driver: none exists for the WoW client.
