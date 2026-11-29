# BuddyRotation

Eigenständiges Rotations-Addon für WoW Retail und Forever.

- BuddyRotation und das Rotationsmodul NRFRotation in NoRushFlow sind immer gleich, nur die Namen unterscheiden sich. Beide haben den vollen Umfang, jeweils für Retail und Forever.
- `Rotation.lua`, `Presets.lua`, `Aurora.lua`, `StyleRetail.lua` und `StyleForever.lua` werden aus `../NoRushFlow` erzeugt. Dort ändern, danach `python3 tools/sync.py` ausführen. Der Check bricht bei Abweichungen ab. `tests/presets.lua` folgt `../NoRushFlow/tests/test_rotation_presets.lua`.
- Eigen sind nur `Client.lua`, `Core.lua` (Makro-Hilfen) und `Initialize.lua` (SavedVariables, Übernahme alter Folgen).
- Bestehende Folgen erhalten: `BuddyRotationCharDB`, die Makroschlüssel `BuddyRot…` und `NRFRot…` sowie die Button-Namen `ForeverBuddySequence…` und `NRFSequence…` nicht umbenennen. `/nq` und `/brq` stehen in vorhandenen Makros.
- Neben NoRushFlow hat NoRushFlow Vorrang: BuddyRotation bleibt dann ruhend und fasst keine Makros an. NoRushFlow kopiert BuddyRotations Folgen einmal je Makroschlüssel (BuddyRotation-Daten werden nur gelesen).
- Prüfen mit `./tools/check.sh --quick BuddyRotation` im Projektstamm. `tools/release.sh --output-dir VERZEICHNIS` baut ein gemeinsames ZIP für Retail und Forever. Spieltest mit `./tools/spieltest.sh BuddyRotation-Retail` bzw. `BuddyRotation-Forever`.
- Release: `RELEASE_NOTES.md` und TOC-Version, Push auf `main`, Workflow „GitHub Release“. Der CurseForge-Webhook (Projekt 1830707) paketiert den Tag. Danach „Wago release“ (Projekt E6gz4nN1) mit Trockenlauf, dann `confirm_new`.
- Commit, Push, Tag und Veröffentlichung nur nach ausdrücklicher Freigabe.
