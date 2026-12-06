"""Derive the shared rotation sources from NoRushFlow. Only names differ between both add-ons.

Edit the originals in ../NoRushFlow, then run `python3 tools/sync.py`. `--check` fails on drift.
"""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT.parent / "NoRushFlow"
HEADER = "-- Generated from NoRushFlow/{} by tools/sync.py. Edit the original.\n"


# Brand values of the rotation module. NoRushFlow keeps its own in Shared/Modules/NRFRotationBrand.lua;
# the key sets must match, so both configurations always define every value.
BRAND = {
    "name": '"BuddyRotation"',
    "title": '"BuddyRotation"',
    "keyPrefix": '"BuddyRot"',
    "deleteDialog": '"BUDDYROTATION_DELETE"',
    "slash": '"BUDDYROTATION"',
    "aliases": '{ "/buddyrotation" }',
}
BRAND_PATTERN = re.compile(r"-- BRAND BEGIN\n(.*?)-- BRAND END\n", re.S)
BRAND_FIELD = re.compile(r"^\s+(\w+) = (.+?),(?:\s+--.*)?$", re.M)


def brand(text):
    text = unwrap(text, "Both")
    match = BRAND_PATTERN.search(text)
    if not match:
        raise SystemExit("sync: brand table markers missing")
    keys = [key for key, _ in BRAND_FIELD.findall(match.group(1))]
    if sorted(keys) != sorted(BRAND):
        raise SystemExit(f"sync: brand keys differ: NoRushFlow {sorted(keys)}, BuddyRotation {sorted(BRAND)}")
    lines = "".join(f"    {key} = {value},\n" for key, value in BRAND.items())
    table = "Buddy.RotationBrand = {\n" + lines + "}\n"
    return "local _, Buddy = ...\n\n-- Brand values of BuddyRotation. Only this table differs from NoRushFlow.\n-- BRAND BEGIN\n" + table + "-- BRAND END\n"


def swap(text, old, new, count):
    found = text.count(old)
    if found != count:
        raise SystemExit(f"sync: expected {count}x {old!r}, found {found}")
    return text.replace(old, new)


def unwrap(text, component):
    head = f'local _, Project = ...\nProject.Register("{component}", "NRF", function(...)\n'
    text = text.rstrip()
    if not text.startswith(head) or not text.endswith("end)"):
        raise SystemExit("sync: unexpected module wrapper")
    return text[len(head):-len("end)")].rstrip() + "\n"


def module(text):
    text = swap(text, "local _, NRF = ...", "local _, Buddy = ...", 1)
    text = text.replace("Project.client", "Buddy.client").replace("Project.Inline", "Buddy.Inline")
    return re.sub(r"\bNRF\b(?=[.\[:,)\s])", "Buddy", text)


def rotation(text):
    text = module(unwrap(text, "Both"))
    text = swap(text, "Project.AuroraMenu(Buddy.Style)", "Buddy.AuroraMenu(Buddy.Style)", 1)
    text = swap(text, "Project.NativeMenu(Buddy.Style)", "Buddy.NativeMenu(Buddy.Style)", 1)
    return text


def compiler(text):
    return module(unwrap(text, "Both"))


def store(text):
    return module(unwrap(text, "Both"))


def presets(text):
    return module(unwrap(text, "Both"))


def style(flavor):
    def convert(text):
        text = unwrap(text, flavor)
        text = swap(text, "local addonName, ns = ...\n",
                    f'local addonName, ns = ...\nif ns.client ~= "{flavor}" then return end\n', 1)
        text = swap(text, "Interface\\\\AddOns\\\\NoRushFlow\\\\Shared\\\\Media\\\\Inter-SemiBold.ttf",
                    "Interface\\\\AddOns\\\\BuddyRotation\\\\Media\\\\Inter-SemiBold.ttf", 1)
        return text.replace("-- Keep this file identical in both Retail addons. Each loads its own copy.\n", "")
    return convert


def aurora(text):
    text = swap(text, "local _, NRF = ...", "local _, Buddy = ...", 1)
    text = swap(text, "function NRF.AuroraMenu", "function Buddy.AuroraMenu", 1)
    text = swap(text, "function NRF.NativeMenu", "function Buddy.NativeMenu", 1)
    text = text.replace("NoRushFlow Aurora \"", "Aurora \"")
    text = re.sub(r"\bNRF\.(SetAuroraVariant|auroraVariant|AuroraColors)", r"Buddy.\1", text)
    return text.replace('"NoRushFlowAuroraButton"', '"BuddyRotationAuroraButton"')


def locale(text):
    return text.replace("local _, Project = ...", "local _, Buddy = ...").replace("Project.", "Buddy.")


FILES = {
    "RotationBrand.lua": ("Shared/Modules/NRFRotationBrand.lua", brand),
    "Rotation.lua": ("Shared/Modules/NRFRotation.lua", rotation),
    "RotationCompiler.lua": ("Shared/Modules/NRFRotationCompiler.lua", compiler),
    "RotationStore.lua": ("Shared/Modules/NRFRotationStore.lua", store),
    "Presets.lua": ("Shared/Modules/NRFRotationPresets.lua", presets),
    "Aurora.lua": ("Shared/Aurora.lua", aurora),
    "StyleRetail.lua": ("Retail/Modules/Menu/Style.lua", style("Retail")),
    "StyleForever.lua": ("Forever/Modules/Menu/Style.lua", style("Forever")),
}


def locale_files():
    folder = SOURCE / "Shared" / "Locales"
    if not folder.is_dir():
        return {}
    return {f"Locales/{path.name}": (f"Shared/Locales/{path.name}", locale)
            for path in sorted(folder.glob("Inline*.lua"))}


def main():
    check = sys.argv[1:] == ["--check"]
    if sys.argv[1:] and not check:
        raise SystemExit("usage: sync.py [--check]")
    if not SOURCE.is_dir():
        if check:
            print("sync: NoRushFlow not found, comparison skipped")
            return
        raise SystemExit("sync: NoRushFlow not found")
    drift = []
    (ROOT / "Locales").mkdir(exist_ok=True)
    for target, (source, convert) in {**FILES, **locale_files()}.items():
        text = HEADER.format(source) + convert((SOURCE / source).read_text())
        path = ROOT / target
        if check:
            if not path.is_file() or path.read_text() != text:
                drift.append(target)
        else:
            path.write_text(text)
    if drift:
        raise SystemExit("sync: differs from NoRushFlow: " + ", ".join(drift))
    print("sync: identical to NoRushFlow apart from names")


if __name__ == "__main__":
    main()
