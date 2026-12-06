# BuddyRotation

Eigenständiges Rotations-Addon für WoW Retail und Forever.

- BuddyRotation und das Rotationsmodul NRFRotation in NoRushFlow sind immer gleich, nur die Namen unterscheiden sich. Beide haben den vollen Umfang, jeweils für Retail und Forever.
- `Rotation.lua`, `RotationCompiler.lua`, `RotationStore.lua`, `Presets.lua`, `Aurora.lua`, `StyleRetail.lua` und `StyleForever.lua` werden aus `../NoRushFlow` erzeugt. Dort ändern, danach `python3 tools/sync.py` ausführen. Der Check bricht bei Abweichungen ab. `tests/presets.lua` folgt `../NoRushFlow/tests/test_rotation_presets.lua`.
- Eigen sind nur `Client.lua`, `Core.lua` (Makro-Hilfen), `Initialize.lua` (SavedVariables, Übernahme alter Folgen) sowie `ElvUI.lua` und `EllesmereUI.lua` (Skins über den Anschluss `skinHook`, den nur BuddyRotation setzt). BuddyRotation nutzt auf beiden Clients den Blizzard-Look (`nativeSkin`).
- Bestehende Folgen erhalten: `BuddyRotationCharDB`, die Makroschlüssel `BuddyRot…` und `NRFRot…` sowie die Button-Namen `ForeverBuddySequence…` und `NRFSequence…` nicht umbenennen. `/nq` und `/brq` stehen in vorhandenen Makros.
- Neben NoRushFlow hat NoRushFlow Vorrang: BuddyRotation bleibt dann ruhend und fasst keine Makros an. NoRushFlow kopiert BuddyRotations Folgen einmal je Makroschlüssel (BuddyRotation-Daten werden nur gelesen).
- Prüfen mit `./tools/check.sh`. `tools/release.sh --output-dir VERZEICHNIS` baut ein gemeinsames ZIP für Retail und Forever. Spieltest mit `./tools/spieltest.sh BuddyRotation-Retail` bzw. `BuddyRotation-Forever`.
- Release (nur nach Freigabe), CurseForge 1830707, Wago E6gz4nN1: TOC-Version und `RELEASE_NOTES.md` (erste Zeile `# vVERSION`) auf `main`, dann Tag `vVERSION` pushen. `-beta.N` in Version und Tag veröffentlicht im Beta-Kanal. Der Workflow „Release“ lädt mit dem BigWigs-Packager zu CurseForge, Wago und GitHub; „Run workflow“ baut und prüft nur. Läufe nie wiederholen, ohne die drei Plattformen zu prüfen. Der alte CurseForge-Webhook muss aus bleiben.

## Arbeitsweise

Gilt wie im Projektstamm (`/mnt/UserData/NoRushFlow/CLAUDE.md`): Zustimmung in beliebigen Worten ist Freigabe; bestätigter Spieltest = lokaler Commit (ein Commit je Thema); Push, Tag und Release nur nach Release-Freigabe, Beta bei großflächigen oder ungetesteten Änderungen; Zauber-IDs und -namen gegen den Client prüfen (`C_Spell`); Testanweisungen kurz (ein Schritt, eine Frage); Ergebnis zuerst.
