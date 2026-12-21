# Switch scope

Presets live either account-wide, shared by every character, or with one character. The player
toggles which list the window shows; saves, edits, deletes and applies act on that list.

## Sub-features

- `scope-toggle` switches between the global and the character list.
- `scope-remember` restores each character's last scope at login.

## How a user gets there

- The `Scope: Global` / `Scope: <character>` button at the top of the main window.

## Where it lives

- [Scope button handler](../../UI/MainFrame.lua#L36): toggles and relabels.
- [NS.SetActiveScope](../../Core.lua#L160): stores the scope per character, closes the editor and
  hides an open special-bar popup before the list changes.
- [NS.GetActivePresets](../../Core.lua#L168): the one accessor every module uses for the list.
- [InitializeDatabase](../../Core.lua#L139): `BarSnapDB` (account) and `BarSnapCharDB`
  (character, with `scope`), defaults merged and presets validated at `PLAYER_LOGIN`.

## How to prove it

Preconditions: one preset saved in the global scope.

- **Toggle.** Click the scope button. It switches between `Scope: Global` and
  `Scope: <character>`, and the list swaps to that scope's presets. A preset saved in one scope is
  not listed in the other.
- **Same name.** Save `Preset #1` in both scopes. Both exist; no ` (2)` suffix.
- **Shared.** Log in on another character and switch it to `Scope: Global`. The global preset is
  listed.
- **Remembered.** Leave the first character on its character scope, `/reload`. The button still
  reads `Scope: <character>`.
- **Editor closes.** Open the editor and click the scope button. The editor closes.
- **Proof.** `/dump BarSnapCharDB.scope` before and after the toggle.

Automated: none.

## Gotchas

- A character BarSnap has not seen starts on its own, empty, character scope, so the global presets
  look missing until the player toggles.
- A `BarSnapDB` or `BarSnapCharDB` that is not a table, from a hand-edited or damaged save, is
  reset with a chat warning, so the addon still loads. A preset slot that is not a table stays in
  the save as it is; login warns how many such slots a preset has, and applying it leaves those
  slots alone instead of clearing them. A preset without an `actions` table is skipped at login
  with a warning rather than treated as an empty capture, which would clear the bars. A real
  capture of empty bars is still an empty table and still clears. A gap in a saved preset list
  keeps the presets after it; login closes the gap in their saved order.
