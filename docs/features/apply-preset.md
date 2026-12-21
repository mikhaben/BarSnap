# Apply a preset

The player restores a saved preset onto the action bars, limited to the categories and bars the
preset has enabled.

## Sub-features

- `apply-filters` skips a disabled bar entirely and skips actions of a disabled category.
- `apply-clear` clears slots the preset does not fill, unless `Keep unlisted slots` is on.
- `apply-macro` finds the saved macro even after a rename or a move between the account and
  character pools.
- `apply-retry` retries a failed placement and reports placed and skipped counts.
- `apply-special-confirm` asks before changing the special bars 7-12.
- `apply-combat` refuses during combat.

## How a user gets there

- The play button (`Apply Preset` tooltip) on a preset row in the main window.

## Where it lives

- [NS.RequestApplyPreset](../../UI/EditorFrame.lua#L201): the combat guard, then the special-bar
  popup or a direct apply.
- [NS.GetAffectedSpecialBars](../../Engine/Restore.lua#L238): which of bars 7-12 the apply would
  place an action on or clear, decided per slot by `SlotAction` like the apply itself.
- [NS.ApplyPreset](../../Engine/Restore.lua#L257): the per-slot walk, per-apply caches and the
  summary message.
- [SlotAction](../../Engine/Restore.lua#L228): bar filter first, then category filter.
- [NS.FindMacroIndex](../../Engine/Restore.lua#L34): the macro lookup chain.

## How to prove it

Preconditions: a preset saved per [Save a preset](save-preset.md); out of combat.

- **Restore.** Move a spell off bar 1, click the preset's play button. Chat prints
  `Applied '<name>' (K actions)` and the spell is back in its slot.
- **Clear.** Put an extra spell in an empty slot on bar 3, apply with `Keep unlisted slots` off.
  The slot is empty afterwards. Repeat with it on: the extra spell stays.
- **Disabled bar.** Turn off `Bar 3` in the editor, change bar 3, apply. Bar 3 is untouched, even
  with `Keep unlisted slots` off.
- **Category.** Put a spell in a slot the preset saved with a macro, turn off `Macros` and apply
  with `Keep unlisted slots` off. No macro is placed and the spell stays in that slot.
- **Macro rename.** Rename a saved macro in `/macro` without changing its body, remove it from the
  bar, apply. The renamed macro returns to its slot.
- **Unavailable.** Save a preset with an item, drop the item from your bags, apply. Chat prints
  `... placed, 1 skipped (unavailable)`.
- **Special-bar popup.** Turn on `Bar 11 (Dragonriding)` for a preset whose bar 11 differs from the
  current one, apply. A popup reads `Applying '<name>' will modify: Bar 11 (Dragonriding).`; `No`
  changes nothing, `Yes` applies. With bar 11 off, or with `Keep unlisted slots` on and no bar 11
  actions saved, no popup appears.
- **Combat.** Apply during combat with a training dummy. Chat warns `Leave combat first` and no bar
  changes.
- **Proof.** `/bs debug` output before and after, from the chat log (see
  [TESTING.md](../../test/TESTING.md)).

Automated: none.

## Gotchas

- A disabled bar, the saved slots of a disabled category and an unreadable saved slot (not a
  table, from a damaged save) all return `LEAVE_SLOT_UNTOUCHED`, which is neither placed nor
  cleared, whatever `Keep unlisted slots` says. Legacy-preset
  migration depends on this: it turns bars above 6 off rather than guess at slots it never scanned.
- Mount and flyout caches live for one apply and are cleared when the last retry resolves, so the
  mount journal can refilter afterwards. The macro caches build lazily, so `NS.FindMacroIndex` also
  works outside an apply.
- Macro lookup: name in the saved pool, then body hash in the saved pool, then body hash in the
  other pool, then `PickupMacro(name)` and let WoW choose. Presets without `isCharacter` search
  both pools, account first.
- Each placement runs in `pcall`, so one WoW API error skips one slot, not the rest of the apply.
- A mount the journal filter hides is placed through its spell ID; Random Favourite Mount uses a
  sentinel ID.
- Retries stop at `NS.RETRY_MAX`, under a hard ceiling that holds even if that constant is wrong,
  and stop if combat starts. The summary waits for every retry, so it can print a moment after the
  click.
- A second apply while the first still has retries pending cancels those retries, so a late retry
  cannot overwrite the newer preset's slot. The cancelled apply prints no summary.
- The popup keeps a reference to the preset and checks on `Yes` that it is still in the active
  scope's list. A preset deleted, or a scope switched, while the popup was open is not applied.
- A bar counts for the popup only when its filter is on and the apply would place an action or
  clear a non-empty slot. It does not compare actions, so a bar whose saved actions already match
  still asks. Bars 13-15 are ordinary visible bars and never ask.
