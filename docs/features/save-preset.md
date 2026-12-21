# Save a preset

The player captures every action on bars 1-15 (slots 1-180) into a new preset in the active scope.

## Sub-features

- `save-scan` records each non-empty slot, sparse, keyed by slot.
- `save-name` names the preset `Preset #N`, de-duplicated within the scope.
- `save-icon` takes the icon of the first slot that has a texture.
- `save-macro-warnings` warns about broken macro references and macros that share a name across
  the account and character pools.

## How a user gets there

- `/bs` or `/barsnap`, or `Open BarSnap` in the settings panel, then `Save Current Bars`.

## Where it lives

- [Save button handler](../../UI/MainFrame.lua#L58): builds the preset (defaults deep-copied, so
  presets never share a filter table), appends it to `NS.GetActivePresets()` and opens the editor.
- [NS.ScanBars](../../Engine/Scanner.lua#L17): classifies each slot. Spells are stored as their
  base spell ID, so a preset survives talent and spec changes; items that are toys become `toy`;
  the legacy `companion` type becomes `toy` or `summonpet`; macros store `isCharacter` and a body
  hash.
- [NS.HashMacroBody](../../Core.lua#L37): DJB2 over the whitespace-normalized body, the same as
  ActionBarProfiles' PackMacro, so reformatting a macro keeps its hash; an empty body hashes to
  `nil`.
- [NS.UniqueName](../../Engine/Validator.lua#L18): appends ` (2)`, ` (3)` within the active scope.

## How to prove it

Preconditions: the build is installed with `./deploy-local.sh` and the client reloaded; the
character has a spell on bar 1, a macro on any bar and is out of combat.

- **Save.** Click `Save Current Bars`. Chat prints `Saved 'Preset #N' (K actions)`, the preset
  appears in the list and the `Edit Preset` window opens on it.
- **Stored.** `/dump #BarSnap.GetActivePresets()` grew by one, and
  `/dump BarSnap.GetActivePresets()[N].actions` lists the slots `/bs debug` shows, macros with
  `isCharacter` and `bodyHash`.
- **Duplicate name.** Delete `Preset #1` while `Preset #2` exists, then save. The new preset is
  named `Preset #2 (2)`.
- **Combat.** Attack a training dummy and click `Save Current Bars`. Chat warns `Leave combat
  first` and the list does not change.
- **Proof.** A screenshot of the list and the chat line.

Automated: none.

## Gotchas

- `CountActions` counts captured slots, so a broken macro reference is warned about and not counted.
- The default name counts presets, not the highest number in use, which is why a delete can lead to
  a ` (2)` suffix.
