# BarSnap features

One file per feature a player would name. Open the file for the feature a task or bug report
touches; its How to prove it section is the in-game check. How those checks run, and who runs them,
is in [test/TESTING.md](../../test/TESTING.md).

- [Save a preset](save-preset.md): `Save Current Bars`, what a scan records, broken or duplicate
  macro warnings.
- [Apply a preset](apply-preset.md): the play button, what gets placed, cleared or left alone,
  macro matching, retries, the special-bar popup, the combat refusal.
- [Edit or delete a preset](edit-preset.md): the `Edit Preset` window (name, icon, filters, keep
  unlisted slots) and the delete popup.
- [Switch scope](scopes.md): account-wide versus per-character presets.
- [Inspect the bars](debug-scan.md): `/bs debug` and the settings panel.

Sweep order: save, edit, apply, scopes, debug. Apply and edit need a saved preset, and the apply
checks read their result through `/bs debug`.
