# v0.2.6

- New font in the rotation window: Inter SemiBold, which also includes Cyrillic.

# v0.2.5

- Retail now uses the standard Blizzard look, like Forever.
- With ElvUI or EllesmereUI, the rotation window and its spellbook button take over that UI's look. ElvUI has priority; each UI's own skinning option is respected.
- Rotation editor: spells under "Extra for your action bar" can now be dragged onto an action bar (not in combat).
- While editing a saved sequence, drag the new icon next to its name straight onto an action bar. Unsaved sequences show "Save first".
- While you drag, the editor and the open spellbook turn see-through and step behind the action bars, then return to normal.
- `/buddyrotation vorlage check` no longer reports healing spells borrowed from the healer specialization as missing. Spells learned at a higher level are listed as coming later, and unknown spell IDs are listed separately.

# v0.2.4

- Extended Forever default rotations; fixed the Retail Mage starter and Affliction spells.
- New "Extra for your action bar" hints in the rotation editor.
- The open editor follows level ups and talent changes.
- The rotation editor lists only upcoming spells of the sequence you are editing.
- Fixed: the bundled Barlow font was missing from the GitHub download.

# v0.2.3

- Synchronized the rotation code with NoRushFlow 1.0.0: preview of upcoming spells in the rotation editor and a more reliable way to open the editor.

# v0.2.2

- Synchronized the rotation code with NoRushFlow 1.0.0.
- When NoRushFlow is loaded, it always stays the main addon. BuddyRotation remains dormant and no longer competes for the rotation.

# v0.2.1

- Added Aurora and Aurora Dark skins for Retail Blizzard frames, with Zygor and Baganator support, and Barlow Semi Condensed as the UI font.
- Sequences are stored per class and specialization.
- Stays dormant when NoRushFlow is loaded, so NoRushFlow handles the sequences.
- Added the Retail interface 12.1.7 (120107) alongside 12.1.5.

# v0.2.0

- Added World of Warcraft Retail support. One download now covers Retail 12.1.5 and Forever 1.60.1.
- Added default sequences for all 40 Retail specializations and 27 Forever talent trees, with cooldown steps and healing sequences for healers. They grow as you learn spells and stop changing once you edit them.
- Added the Single-Button Assistant as its own step in Retail damage sequences when available.
- Rebuilt the rotation window with a searchable spell list, scrollable steps and repeat, order and mouseover controls.
- Missing character macros are restored for saved sequences.
- Added an addon icon and an addon compartment entry.
- Alongside NoRushFlow, BuddyRotation takes priority and copies its saved sequences.
- Existing BuddyRotation sequences and action bar macros are kept.

Default sequences are starting points, not verified optimal priorities.
