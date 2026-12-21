# Inspect the bars

`/bs debug` prints what WoW reports in every action slot, so the player (and a bug report) can map
the bars they see to BarSnap's bar numbers. The settings panel lists the commands and opens the
window.

## Sub-features

- `debug-summary` prints each non-empty bar with its label, slot range and action count.
- `debug-slots` prints every non-empty slot: type and id, and for a macro its index, name and pool.
- `settings-panel` shows the version, the commands and an `Open BarSnap` button.

## How a user gets there

- `/bs debug` (or `/barsnap debug`).
- Game menu, `Options`, `AddOns`, `BarSnap`.

## Where it lives

- [NS.DebugScan](../../Engine/Scanner.lua#L122): the dump.
- [Slash handler](../../Core.lua#L194): `debug` versus toggling the window.
- [NS.InitializeSettings](../../UI/Settings.lua#L6): the settings panel; its version comes from
  the TOC through `C_AddOns.GetAddOnMetadata`.

## How to prove it

Preconditions: the character has actions on bar 1 and on one of Action Bar 6-8.

- **Summary.** `/bs debug`. Chat starts with the `MAX_ACCOUNT_MACROS` line, then `Active bars:`
  with `Bar 1 (Main) [slots 1-12]` and the matching `Bar 13 (UI 6)` to `Bar 15 (UI 8)` line.
- **Slots.** Each non-empty slot prints as `bar B slot S: <type> id=<id>`; a character macro shows
  `pool=char`.
- **Empty.** On a character with empty bars the dump ends `(all 180 slots empty)`.
- **Settings.** Open the BarSnap settings page. The title shows `BarSnap` and the version from the
  TOC; `Open BarSnap` toggles the main window.
- **Proof.** The dump from the chat log.

Automated: none.

## Gotchas

- The pool shown is a guess from the macro index (`id > MAX_ACCOUNT_MACROS`), the same rule the
  scanner uses for `isCharacter`.
