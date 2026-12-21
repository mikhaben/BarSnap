# Edit or delete a preset

The player renames a preset, picks its icon, chooses which categories and bars it restores, or
deletes it.

## Sub-features

- `edit-name` renames, trimmed and de-duplicated within the scope.
- `edit-icon` picks the preset's icon from the icons of its own actions.
- `edit-filters` toggles the six categories and the fifteen bars, with a warning when nothing would
  restore.
- `edit-keep-unlisted` toggles `Keep unlisted slots`.
- `delete` removes a preset after a confirmation popup.

## How a user gets there

- The gear button (`Edit Preset` tooltip) on a preset row.
- `Save Current Bars` opens the editor on the new preset.
- The trash button (`Delete Preset` tooltip) on a preset row, for `delete`.

## Where it lives

- [NS.CreateEditorFrame](../../UI/EditorFrame.lua#L227): the `Edit Preset` window docked beside
  the main window, and every control's handler. Edits write straight into the preset table.
- [ShowIconPicker](../../UI/EditorFrame.lua#L65): the `Choose Icon` grid.
- [NS.UpdateCategoryWarning](../../UI/EditorFrame.lua#L432): the all-disabled warning.
- [Delete popup](../../UI/EditorFrame.lua#L167) and [NS.InitPresetRow](../../UI/PresetRow.lua#L26),
  which shows it.
- Bar labels and tooltips: `NS.BAR_LABELS` and `NS.BAR_TOOLTIPS` in
  [Constants.lua](../../Constants.lua#L37).

## How to prove it

Preconditions: at least two presets saved per [Save a preset](save-preset.md).

- **Rename.** Open the editor, type `Farming` in the name box, press Enter. The row reads
  `Farming`. Give the second preset the same name: it becomes `Farming (2)`.
- **Revert.** Clear the name box and press Enter, or type and press Escape. The old name returns.
- **Icon.** Click `Change Icon`. The `Choose Icon` grid shows the preset's action icons with a check
  on the current one. Click another; the editor icon and the row icon both change. A battle pet
  and a flyout (a Mage's portals, say) show their own icons.
- **Filters.** Untick every box under `Restore categories`. `All filters disabled — nothing will
  restore!` appears. Tick one back and it goes. Unticking every box under `Action bars` shows it
  too. Hover `Bar 7 (Special)` for its slot range tooltip.
- **Persist.** `/reload`, reopen the editor. The name, icon, filters and `Keep unlisted slots`
  are as you left them.
- **Delete.** Click the trash button. `Delete preset '<name>'?` appears; `No` keeps it, `Yes`
  removes the row and closes the editor.
- **Proof.** A screenshot of the editor and the list after the reload.

Automated: none.

## Gotchas

- The editor tracks its preset by list index, so anything that removes a preset or switches the
  list closes it first. The delete popup and the scope toggle both do.
- The delete popup keeps a reference to the preset and checks on `Yes` that it is still in the
  active scope's list, so a scope switch while it is open deletes nothing.
- Bars 7-12 have generic labels because which class form uses which page varies by class, spec and
  patch. `/bs debug` shows where a character's actions really are.
- A flyout's icon comes from its spellbook entry through `NS.GetFlyoutIcon`, because a flyout ID
  is not a spell ID. A flyout the character no longer has shows no icon.
- The game writes SavedVariables on `/reload` and logout, not on each click; a client crash loses
  the session's edits.
